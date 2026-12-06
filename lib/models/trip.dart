import 'place.dart';

import 'package:flutter/material.dart';

enum TripExpenseCategory {
  transportation('Տրանսպորտ', '🚗'),
  accommodation('Կացություն', '🛏'),
  food('Սնունդ', '🍽'),
  tickets('Տոմսեր', '🎟'),
  entertainment('Ժամանց', '🎭'),
  other('Այլ', '＋');

  const TripExpenseCategory(this.label, this.emoji);
  final String label;
  final String emoji;
}

class TripExpense {
  TripExpense({
    required this.category,
    required this.amount,
    required this.description,
    required this.date,
    this.id,
  });

  int? id;
  final TripExpenseCategory category;
  final double amount;
  final String description;
  final DateTime date;

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'category': category.name,
    'amount': amount,
    'description': description,
    'date': date.toIso8601String().substring(0, 10),
  };

  factory TripExpense.fromJson(Map<String, dynamic> json) => TripExpense(
    id: json['id'] as int?,
    category: TripExpenseCategory.values.firstWhere(
      (value) => value.name == json['category'],
      orElse: () => TripExpenseCategory.other,
    ),
    amount: (json['amount'] as num).toDouble(),
    description: json['description'] as String? ?? '',
    date: DateTime.parse(json['date'] as String),
  );
}

class TripPlace {
  TripPlace({
    required this.place,
    required this.arrivalTime,
    this.visitMinutes = 90,
    this.notes = '',
    this.id,
  });

  int? id;
  final Place place;
  DateTime arrivalTime;
  int visitMinutes;
  String notes;

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'placeId': place.id,
    'place': {
      'id': place.id,
      'name': place.name,
      'type': place.type,
      'description': place.description,
      'imagePath': place.imagePath,
      'latitude': place.latitude,
      'longitude': place.longitude,
      'rating': place.rating,
      'city': place.city,
    },
    'arrivalTime': arrivalTime.toIso8601String(),
    'visitMinutes': visitMinutes,
    'notes': notes,
  };

  factory TripPlace.fromJson(Map<String, dynamic> json) {
    final rawPlace = json['place'] as Map<String, dynamic>?;
    if (rawPlace == null) {
      throw const FormatException('Trip visit is missing its place data.');
    }
    return TripPlace(
      id: json['id'] as int?,
      place: Place(
        id: rawPlace['id'] as int,
        name: rawPlace['name'] as String,
        type: rawPlace['type'] as String,
        description: rawPlace['description'] as String,
        imagePath: (rawPlace['imagePath'] ?? rawPlace['image_path']) as String,
        latitude: (rawPlace['latitude'] as num).toDouble(),
        longitude: (rawPlace['longitude'] as num).toDouble(),
        rating: (rawPlace['rating'] as num).toDouble(),
        city: rawPlace['city'] as String? ?? '',
      ),
      arrivalTime: DateTime.parse(json['arrivalTime'] as String),
      visitMinutes: json['visitMinutes'] as int? ?? 90,
      notes: json['notes'] as String? ?? '',
    );
  }
}

class TripDay {
  TripDay({required this.dayNumber, required this.date});

  final int dayNumber;
  final DateTime date;
  final List<TripPlace> places = [];

  Map<String, dynamic> toJson() => {
    'dayNumber': dayNumber,
    'date': date.toIso8601String().substring(0, 10),
    'places': places.map((place) => place.toJson()).toList(),
  };

  factory TripDay.fromJson(Map<String, dynamic> json) {
    final day = TripDay(
      dayNumber: json['dayNumber'] as int,
      date: DateTime.parse(json['date'] as String),
    );
    day.places.addAll(
      (json['places'] as List? ?? const []).map(
        (item) => TripPlace.fromJson(item as Map<String, dynamic>),
      ),
    );
    return day;
  }
}

class Trip {
  Trip({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required List<Place> places,
    this.description = '',
    this.coverImage = '',
    this.numberOfTravelers = 1,
    this.preferences = const [],
    this.estimatedBudget = 0,
    List<TripDay>? days,
    List<TripExpense>? expenses,
    this.serverActualExpenses,
    this.serverStatus,
    this.serverSummary,
  }) : days = days ?? _makeDays(startDate, endDate),
       expenses = expenses ?? [] {
    if (this.days.every((day) => day.places.isEmpty)) {
      for (final place in places) {
        this.days.first.places.add(
          TripPlace(
            place: place,
            arrivalTime: this.days.first.date.add(const Duration(hours: 9)),
          ),
        );
      }
    }
  }

  final int id;
  String name;
  DateTime startDate;
  DateTime endDate;
  String description;
  String coverImage;
  int numberOfTravelers;
  List<String> preferences;
  double estimatedBudget;
  final List<TripDay> days;
  final List<TripExpense> expenses;
  double? serverActualExpenses;
  String? serverStatus;
  Map<String, dynamic>? serverSummary;

  List<Place> get places => [
    for (final day in days)
      for (final visit in day.places) visit.place,
  ];

  double get actualExpenses =>
      serverActualExpenses ??
      expenses.fold(0, (total, expense) => total + expense.amount);

  double get perTravelerCost =>
      (serverSummary?['perTraveler'] as num?)?.toDouble() ??
      actualExpenses / numberOfTravelers;

  bool get overBudget =>
      serverSummary?['overBudget'] as bool? ??
      actualExpenses > estimatedBudget;

  double categoryTotal(TripExpenseCategory category) {
    final serverCategories = serverSummary?['byCategory'] as List?;
    if (serverCategories != null) {
      for (final raw in serverCategories) {
        final item = raw as Map<String, dynamic>;
        if (item['category'] == category.name) {
          return (item['total'] as num).toDouble();
        }
      }
      return 0;
    }
    return expenses
        .where((expense) => expense.category == category)
        .fold<double>(0, (sum, expense) => sum + expense.amount);
  }

  double categoryShare(TripExpenseCategory category) {
    final serverCategories = serverSummary?['byCategory'] as List?;
    if (serverCategories != null) {
      for (final raw in serverCategories) {
        final item = raw as Map<String, dynamic>;
        if (item['category'] == category.name) {
          return (item['share'] as num).toDouble();
        }
      }
      return 0;
    }
    return actualExpenses == 0 ? 0 : categoryTotal(category) / actualExpenses;
  }

  String get status {
    if (serverStatus != null) return serverStatus!;
    final today = DateUtils.dateOnly(DateTime.now());
    if (today.isBefore(DateUtils.dateOnly(startDate))) return 'Առաջիկա';
    if (!today.isAfter(DateUtils.dateOnly(endDate))) return 'Ընթացքում';
    return 'Ավարտված';
  }

  Trip duplicate() {
    final copy = Trip(
      id: DateTime.now().microsecondsSinceEpoch,
      name: '$name (պատճեն)',
      startDate: startDate,
      endDate: endDate,
      places: const [],
      description: description,
      coverImage: coverImage,
      numberOfTravelers: numberOfTravelers,
      preferences: List.of(preferences),
      estimatedBudget: estimatedBudget,
      expenses: [
        for (final expense in expenses)
          TripExpense(
            category: expense.category,
            amount: expense.amount,
            description: expense.description,
            date: expense.date,
          ),
      ],
    );
    for (var index = 0; index < days.length; index++) {
      if (index >= copy.days.length) break;
      for (final visit in days[index].places) {
        copy.days[index].places.add(
          TripPlace(
            place: visit.place,
            arrivalTime: copy.days[index].date.add(
              Duration(
                hours: visit.arrivalTime.hour,
                minutes: visit.arrivalTime.minute,
              ),
            ),
            visitMinutes: visit.visitMinutes,
            notes: visit.notes,
          ),
        );
      }
    }
    return copy;
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'startDate': startDate.toIso8601String().substring(0, 10),
    'endDate': endDate.toIso8601String().substring(0, 10),
    'coverImage': coverImage,
    'numberOfTravelers': numberOfTravelers,
    'preferences': preferences,
    'estimatedBudget': estimatedBudget,
    'days': days.map((day) => day.toJson()).toList(),
    'expenses': expenses.map((expense) => expense.toJson()).toList(),
  };

  factory Trip.fromJson(Map<String, dynamic> json) {
    final startDate = DateTime.parse(json['startDate'] as String);
    final endDate = DateTime.parse(json['endDate'] as String);
    final days = (json['days'] as List? ?? const [])
        .map((item) => TripDay.fromJson(item as Map<String, dynamic>))
        .toList();
    return Trip(
      id: json['id'] as int,
      name: json['name'] as String,
      startDate: startDate,
      endDate: endDate,
      places: const [],
      description: json['description'] as String? ?? '',
      coverImage: json['coverImage'] as String? ?? '',
      numberOfTravelers: json['numberOfTravelers'] as int? ?? 1,
      preferences: (json['preferences'] as List? ?? const []).cast<String>(),
      estimatedBudget: (json['estimatedBudget'] as num? ?? 0).toDouble(),
      days: days,
      expenses: (json['expenses'] as List? ?? const [])
          .map((item) => TripExpense.fromJson(item as Map<String, dynamic>))
          .toList(),
      serverActualExpenses: (json['actualExpenses'] as num?)?.toDouble(),
      serverStatus: json['status'] as String?,
      serverSummary: json['summary'] as Map<String, dynamic>?,
    );
  }

  void applyServerData(Trip saved) {
    serverActualExpenses = saved.serverActualExpenses;
    serverStatus = saved.serverStatus;
    serverSummary = saved.serverSummary;
    expenses
      ..clear()
      ..addAll(saved.expenses);
    days
      ..clear()
      ..addAll(saved.days);
  }

  static List<TripDay> _makeDays(DateTime start, DateTime end) {
    final days = <TripDay>[];
    final count =
        DateUtils.dateOnly(end).difference(DateUtils.dateOnly(start)).inDays +
        1;
    if (count < 1) {
      throw ArgumentError.value(
        end,
        'endDate',
        'Must be on or after startDate.',
      );
    }
    for (var index = 0; index < count; index++) {
      days.add(
        TripDay(
          dayNumber: index + 1,
          date: DateUtils.dateOnly(start).add(Duration(days: index)),
        ),
      );
    }
    return days;
  }
}

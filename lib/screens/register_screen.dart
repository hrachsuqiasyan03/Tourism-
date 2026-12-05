import 'package:flutter/material.dart';

import '../services/app_settings.dart';
import '../services/guest_access.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  @override
  Widget build(BuildContext context) {
    final language = AppSettings.language.value;
    final labels = _RegisterLabels.forLanguage(language);

    return Scaffold(
      appBar: AppBar(title: Text(labels.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ValueListenableBuilder<AppLanguage>(
          valueListenable: AppSettings.language,
          builder: (context, selectedLanguage, _) {
            final selectedLabels = _RegisterLabels.forLanguage(
              selectedLanguage,
            );
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LanguageSelector(
                  selected: selectedLanguage,
                  onChanged: (value) => AppSettings.language.value = value,
                ),
                const SizedBox(height: 18),
                TextField(
                  decoration: InputDecoration(
                    labelText: selectedLabels.name,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  decoration: InputDecoration(
                    labelText: selectedLabels.email,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: selectedLabels.password,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      GuestAccess.isGuest = false;
                      Navigator.pop(context, true);
                    },
                    child: Text(selectedLabels.register),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RegisterLabels {
  const _RegisterLabels({
    required this.title,
    required this.name,
    required this.email,
    required this.password,
    required this.register,
    required this.language,
  });

  final String title;
  final String name;
  final String email;
  final String password;
  final String register;
  final String language;

  factory _RegisterLabels.forLanguage(AppLanguage language) {
    switch (language) {
      case AppLanguage.english:
        return const _RegisterLabels(
          title: 'Register',
          name: 'Name',
          email: 'Email',
          password: 'Password',
          register: 'Register',
          language: 'Language',
        );
      case AppLanguage.russian:
        return const _RegisterLabels(
          title: 'Регистрация',
          name: 'Имя',
          email: 'Эл. почта',
          password: 'Пароль',
          register: 'Зарегистрироваться',
          language: 'Язык',
        );
      case AppLanguage.armenian:
        return const _RegisterLabels(
          title: 'Գրանցում',
          name: 'Անուն',
          email: 'Էլ. փոստ',
          password: 'Գաղտնաբառ',
          register: 'Գրանցվել',
          language: 'Լեզու',
        );
    }
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({required this.selected, required this.onChanged});

  final AppLanguage selected;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<AppLanguage>(
                isExpanded: true,
                value: selected,
                itemHeight: 56,
                items: AppLanguage.values
                    .map(
                      (language) => DropdownMenuItem(
                        value: language,
                        child: Text('${language.flag}  ${language.name}'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) onChanged(value);
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

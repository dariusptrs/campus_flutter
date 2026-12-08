// Run with: flutter run -t lib/dev/tum_card_preview.dart
// Debug-only synthetic preview. Does not read or write the real card cache.
import 'dart:convert';

import 'package:campus_flutter/personComponent/model/personDetails/organisation.dart';
import 'package:campus_flutter/tumCardComponent/model/tum_card.dart';
import 'package:campus_flutter/tumCardComponent/views/information_view.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kDebugMode) {
    runApp(const MaterialApp(home: Scaffold(body: Text('Debug preview only'))));
    return;
  }
  await EasyLocalization.ensureInitialized();
  final image = await rootBundle.load(
    'assets/images/placeholders/portrait_placeholder.png',
  );
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('de')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: Builder(
        builder: (context) => MaterialApp(
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          home: _Preview(image: base64Encode(image.buffer.asUint8List())),
        ),
      ),
    ),
  );
}

class _Preview extends StatefulWidget {
  const _Preview({required this.image});
  final String image;

  @override
  State<_Preview> createState() => _PreviewState();
}

enum _PreviewRole { student, employee, both }

class _PreviewState extends State<_Preview> {
  TumCardValidity _scenario = TumCardValidity.expired;
  _PreviewRole _role = _PreviewRole.student;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final (start, end) = switch (_scenario) {
      TumCardValidity.current => (
        now.subtract(const Duration(days: 1)),
        now.add(const Duration(days: 30)),
      ),
      TumCardValidity.expired => (
        now.subtract(const Duration(days: 30)),
        now.subtract(const Duration(days: 1)),
      ),
      TumCardValidity.notYetValid => (
        now.add(const Duration(days: 1)),
        now.add(const Duration(days: 30)),
      ),
      TumCardValidity.invalid => (
        now.add(const Duration(days: 30)),
        now.subtract(const Duration(days: 1)),
      ),
    };
    final isStudent = _role != _PreviewRole.employee;
    final isEmployee = _role != _PreviewRole.student;
    final card = TumCard(
      id: 'PREVIEW',
      name: 'DEMO — NOT AN ID',
      birthday: isStudent ? DateTime(2000) : null,
      studyID: isStudent ? 'DEMO' : null,
      chipID: 'DEMO',
      semester: isStudent ? '26W' : null,
      validFrom: start,
      // Employee-only cards have no end date, so only the start matters.
      validUntil: isStudent ? end : null,
      organisations: [
        if (isEmployee)
          Organisation(name: 'DEMO Chair of Software Engineering'),
      ],
      image: widget.image,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('TUM Card · DEBUG PREVIEW')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Synthetic data · not valid identification',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          DropdownButton<_PreviewRole>(
            value: _role,
            isExpanded: true,
            items: _PreviewRole.values
                .map(
                  (value) =>
                      DropdownMenuItem(value: value, child: Text(value.name)),
                )
                .toList(),
            onChanged: (value) => setState(() => _role = value!),
          ),
          DropdownButton<TumCardValidity>(
            value: _scenario,
            isExpanded: true,
            items: TumCardValidity.values
                .map(
                  (value) =>
                      DropdownMenuItem(value: value, child: Text(value.name)),
                )
                .toList(),
            onChanged: (value) => setState(() => _scenario = value!),
          ),
          InformationView(tumCard: card),
        ],
      ),
    );
  }
}

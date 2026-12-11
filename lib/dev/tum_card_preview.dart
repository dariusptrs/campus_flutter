// Run with: flutter run -t lib/dev/tum_card_preview.dart
// Debug-only synthetic preview. Opens the real TUM Card sheet, fed with fake
// cards instead of TUMonline, so it never reads or writes the real card cache.
import 'dart:convert';

import 'package:campus_flutter/navigation_service.dart';
import 'package:campus_flutter/personComponent/model/personDetails/organisation.dart';
import 'package:campus_flutter/personComponent/model/profile/profile.dart';
import 'package:campus_flutter/tumCardComponent/model/personal_card.dart';
import 'package:campus_flutter/tumCardComponent/model/student_card.dart';
import 'package:campus_flutter/tumCardComponent/model/tum_card.dart';
import 'package:campus_flutter/tumCardComponent/viewModel/tum_card_viewmodel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
  final settings = _PreviewSettings(base64Encode(image.buffer.asUint8List()));
  final viewModel = TumCardViewModel(
    fetchStudentCards: (_) async => (DateTime.now(), [?settings.studentCard()]),
    fetchPersonalCards: (_) async =>
        (DateTime.now(), [settings.personalCard()]),
    fetchProfile: () async => settings.profile(),
    personalCardsEnabled: true,
  )..fetch(false);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            _Preview(settings: settings, viewModel: viewModel),
      ),
    ],
  );
  runApp(
    ProviderScope(
      overrides: [tumCardViewModel.overrideWith((ref) => viewModel)],
      child: EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('de')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        child: Builder(
          builder: (context) => MaterialApp.router(
            routerConfig: router,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
          ),
        ),
      ),
    ),
  );
}

enum _PreviewRole { student, employee, both }

/// What the fake TUMonline returns; changed by the dropdowns.
class _PreviewSettings {
  _PreviewSettings(this.image);

  final String image;
  _PreviewRole role = _PreviewRole.student;
  TumCardValidity validity = TumCardValidity.expired;

  Profile profile() => Profile(
    obfuscatedIDStudent: role == _PreviewRole.employee ? null : 'DEMO',
    obfuscatedIDEmployee: role == _PreviewRole.student ? null : 'DEMO',
  );

  StudentCard? studentCard() {
    if (role == _PreviewRole.employee) return null;
    final (start, end) = _validityDates();
    return StudentCard(
      id: 'PREVIEW',
      name: 'Max Mustermann',
      birthday: DateTime(2003, 5, 14),
      studyID: '03712345',
      chipID: '04A1B2C3D4E5F6',
      semester: '${start.year % 100}${start.month == 10 ? 'W' : 'S'}',
      validFrom: start,
      validUntil: end,
      studies: [
        Subject(
          name: 'Informatik',
          degree: 'Bachelor of Science',
          degreeShort: 'B.Sc.',
          id: 'PREVIEW-1',
        ),
      ],
      libraryCode: '0012345678',
      image: image,
    );
  }

  // PersonalCards have no end date, so only the start applies.
  PersonalCard personalCard() => PersonalCard(
    id: 'PREVIEW',
    name: 'Max Mustermann',
    validFrom: _validityDates().$1,
    organisations: [
      Organisation(
        name: 'TUM School of Computation, Information and Technology',
      ),
    ],
    libraryCode: '0087654321',
    image: image,
  );

  /// The semester containing [day]: summer 1 Apr–30 Sep, winter 1 Oct–31 Mar.
  static (DateTime, DateTime) _semester(DateTime day) {
    if (day.month >= 4 && day.month < 10) {
      return (DateTime(day.year, 4, 1), DateTime(day.year, 9, 30, 23, 59, 59));
    }
    final year = day.month < 4 ? day.year - 1 : day.year;
    return (DateTime(year, 10, 1), DateTime(year + 1, 3, 31, 23, 59, 59));
  }

  (DateTime, DateTime) _validityDates() {
    final current = _semester(DateTime.now());
    return switch (validity) {
      TumCardValidity.current => current,
      TumCardValidity.expired => _semester(
        current.$1.subtract(const Duration(days: 1)),
      ),
      TumCardValidity.notYetValid => _semester(
        current.$2.add(const Duration(days: 1)),
      ),
      // Ends before it starts.
      TumCardValidity.invalid => (current.$2, current.$1),
    };
  }
}

class _Preview extends StatefulWidget {
  const _Preview({required this.settings, required this.viewModel});

  final _PreviewSettings settings;
  final TumCardViewModel viewModel;

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  void _update(VoidCallback change) {
    setState(change);
    widget.viewModel.fetch(true);
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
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
            value: settings.role,
            isExpanded: true,
            items: _PreviewRole.values
                .map(
                  (value) =>
                      DropdownMenuItem(value: value, child: Text(value.name)),
                )
                .toList(),
            onChanged: (value) => _update(() => settings.role = value!),
          ),
          DropdownButton<TumCardValidity>(
            value: settings.validity,
            isExpanded: true,
            items: TumCardValidity.values
                .map(
                  (value) =>
                      DropdownMenuItem(value: value, child: Text(value.name)),
                )
                .toList(),
            onChanged: (value) => _update(() => settings.validity = value!),
          ),
          const SizedBox(height: 16),
          FilledButton(
            // The same sheet the app opens from the card icon on Home.
            onPressed: () => NavigationService.openTumCardSheet(context),
            child: const Text('Open TUM Card'),
          ),
        ],
      ),
    );
  }
}

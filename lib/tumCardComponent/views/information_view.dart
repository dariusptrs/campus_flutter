import 'package:campus_flutter/base/extensions/base_64_decode_image_data.dart';
import 'package:campus_flutter/base/util/card_with_padding.dart';
import 'package:campus_flutter/base/util/string_parser.dart';
import 'package:campus_flutter/tumCardComponent/model/tum_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:campus_flutter/tumCardComponent/views/tum_card_validity_badge.dart';

class InformationView extends StatelessWidget {
  const InformationView({super.key, required this.tumCard});

  final TumCard tumCard;

  /// Study programs and organisation units each show at most this many.
  static const _maxListedEntries = 4;

  @override
  Widget build(BuildContext context) {
    return CardWithPadding(
      child: Column(
        children: [
          const Padding(padding: EdgeInsets.symmetric(vertical: 5.0)),
          _titleLogo(context),
          const Padding(padding: EdgeInsets.symmetric(vertical: 10.0)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _profileImage(),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 10.0)),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _name(context),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 2.5)),
                    _roleChips(context),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 2.5)),
                    if (tumCard.birthday case final birthday?)
                      _infoEntryRow(
                        context.tr("birthday"),
                        DateFormat("dd.MM.yyyy", "de").format(birthday),
                      ),
                    if (tumCard.studyID case final studyID?)
                      _infoEntryRow(context.tr("studyId"), studyID),
                    if (tumCard.semester case final semester?)
                      _infoEntryRow(
                        "Semester",
                        StringParser.toShortSemesterName(context, semester),
                      ),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 5.0)),
                    ..._currentSubjects(context),
                    ..._organisations(context),
                  ],
                ),
              ),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 5.0)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (tumCard.validUntil case final validUntil?) ...[
                Expanded(child: _validUntil(context, validUntil)),
                const SizedBox(width: 12),
              ] else
                const Spacer(),
              TumCardValidityBadge(tumCard: tumCard),
            ],
          ),
        ],
      ),
    );
  }

  Widget _titleLogo(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 1, // 1/3 of the width
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: _tumLogo(context),
            ),
          ),
        ),
        Expanded(
          flex: 2, // 2/3 of the width
          child: Center(child: _title(context)),
        ),
      ],
    );
  }

  Widget _tumLogo(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(0.0),
      child: Image.asset(
        isDark
            ? 'assets/images/logos/tum-logo-white.png'
            : 'assets/images/logos/tum-logo-blue.png',
        fit: BoxFit.contain,
        height: 25,
      ),
    );
  }

  Widget _profileImage() {
    return Expanded(
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(4.0)),
        child: Image(
          image: Image.memory(base64DecodeImageData(tumCard.image)).image,
        ),
      ),
    );
  }

  Widget _title(BuildContext context) {
    return Text(
      context.tr("tumCard"),
      style: Theme.of(context).textTheme.titleLarge
          ?.apply(color: Theme.of(context).colorScheme.onSurface),
    );
  }

  Widget _name(BuildContext context) {
    return Text(
      tumCard.name,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
    );
  }

  Widget _infoEntryRow(String title, String information) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            "$title:",
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(flex: 3, child: Text(information)),
      ],
    );
  }

  Widget _roleChips(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children:
          [
            if (tumCard.isStudent) context.tr("tumCardStudent"),
            if (tumCard.isEmployee) context.tr("tumCardEmployee"),
          ].map((label) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
    );
  }

  List<Widget> _currentSubjects(BuildContext context) {
    return [
      for (final studyProgram in tumCard.studies.take(_maxListedEntries))
        Text(_subjectBuilder(studyProgram)),
    ];
  }

  List<Widget> _organisations(BuildContext context) {
    return [
      for (final name
          in tumCard.organisations
              .map((organisation) => organisation.name)
              .nonNulls
              .take(_maxListedEntries))
        Text(name),
    ];
  }

  String _subjectBuilder(Subject studyProgram) {
    return "${studyProgram.name}${studyProgram.degreeShort != null ? " (${studyProgram.degreeShort})" : ""}";
  }

  Widget _validUntil(BuildContext context, DateTime validUntil) {
    return Text(
      "${context.tr("validUntil")}: ${DateFormat("dd.MM.yyyy", "de").format(validUntil)}",
      style: Theme.of(context).textTheme.bodyLarge
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

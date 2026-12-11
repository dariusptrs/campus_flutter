import 'package:campus_flutter/base/util/string_parser.dart';
import 'package:campus_flutter/tumCardComponent/model/student_card.dart';
import 'package:campus_flutter/tumCardComponent/views/tum_card_layout.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

class StudentCardInformationView extends StatelessWidget {
  const StudentCardInformationView({super.key, required this.studentCard});

  final StudentCard studentCard;

  @override
  Widget build(BuildContext context) {
    return TumCardLayout(
      card: studentCard,
      title: context.tr("studentCard"),
      validUntil: studentCard.validUntil,
      details: [
        TumCardInfoRow(
          title: context.tr("birthday"),
          information: DateFormat(
            "dd.MM.yyyy",
            "de",
          ).format(studentCard.birthday),
        ),
        TumCardInfoRow(
          title: context.tr("studyId"),
          information: studentCard.studyID,
        ),
        TumCardInfoRow(
          title: "Semester",
          information: StringParser.toShortSemesterName(
            context,
            studentCard.semester,
          ),
        ),
        const Padding(padding: EdgeInsets.symmetric(vertical: 5.0)),
        for (final studyProgram in studentCard.studies.take(
          TumCardLayout.maxListedEntries,
        ))
          Text(_subjectBuilder(studyProgram)),
      ],
    );
  }

  String _subjectBuilder(Subject studyProgram) {
    return "${studyProgram.name}${studyProgram.degreeShort != null ? " (${studyProgram.degreeShort})" : ""}";
  }
}

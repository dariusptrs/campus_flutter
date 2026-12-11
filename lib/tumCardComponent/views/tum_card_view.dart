import 'package:campus_flutter/base/enums/error_handling_view_type.dart';
import 'package:campus_flutter/base/errorHandling/error_handling_router.dart';
import 'package:campus_flutter/base/extensions/context.dart';
import 'package:campus_flutter/base/util/delayed_loading_indicator.dart';
import 'package:campus_flutter/base/util/last_updated_text.dart';
import 'package:campus_flutter/base/util/refresh_button.dart';
import 'package:campus_flutter/tumCardComponent/model/tum_card.dart';
import 'package:campus_flutter/tumCardComponent/viewModel/tum_card_viewmodel.dart';
import 'package:campus_flutter/tumCardComponent/views/bar_code_view.dart';
import 'package:campus_flutter/tumCardComponent/views/personal_card_information_view.dart';
import 'package:campus_flutter/tumCardComponent/views/student_card_information_view.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The TUM Card sheet: the StudentCard, the PersonalCard, or both.
class TumCardView extends ConsumerWidget {
  const TumCardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder(
      stream: ref.watch(tumCardViewModel).cards,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final state = snapshot.data!;
          if (state.isEmpty) {
            return tumCardMessage(context, isEmployee: state.isEmployeeOnly);
          }
          return TumCardsContent(
            state: state,
            header: (lastFetched) => _header(lastFetched, context, ref),
          );
        } else if (snapshot.hasError) {
          return ErrorHandlingRouter(
            error: snapshot.error!,
            stackTrace: snapshot.stackTrace,
            errorHandlingViewType: ErrorHandlingViewType.fullScreen,
            retry: (() => ref.read(tumCardViewModel).fetch(true)),
          );
        } else {
          return DelayedLoadingIndicator(name: context.tr("tumCard"));
        }
      },
    );
  }

  Widget _header(DateTime? lastFetched, BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RefreshButton(
          padding: EdgeInsets.symmetric(horizontal: context.padding),
          isLoading: ref.read(tumCardViewModel).isLoading,
          onRefresh: () => ref.read(tumCardViewModel).fetch(true),
        ),
        if (lastFetched != null) Expanded(child: LastUpdatedText(lastFetched)),
        IconButton(
          padding: EdgeInsets.symmetric(horizontal: context.padding),
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}

enum TumCardKind { student, personal }

/// Shows the person's cards; with both, a Student | Employee toggle.
/// [state] must not be empty.
class TumCardsContent extends StatefulWidget {
  const TumCardsContent({super.key, required this.state, this.header});

  final TumCardsState state;

  /// Built with the "last updated" time of the card on screen.
  final Widget Function(DateTime? lastFetched)? header;

  @override
  State<TumCardsContent> createState() => _TumCardsContentState();
}

class _TumCardsContentState extends State<TumCardsContent> {
  TumCardKind _selected = TumCardKind.student;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final kinds = [
      if (state.studentCard != null) TumCardKind.student,
      if (state.personalCard != null) TumCardKind.personal,
    ];
    // After a refresh the selected card may be gone; fall back to the other.
    final selected = kinds.contains(_selected) ? _selected : kinds.first;
    final (
      TumCard card,
      Widget information,
      DateTime? lastFetched,
    ) = switch (selected) {
      TumCardKind.student => (
        state.studentCard!,
        StudentCardInformationView(studentCard: state.studentCard!),
        state.studentSaved,
      ),
      TumCardKind.personal => (
        state.personalCard!,
        PersonalCardInformationView(personalCard: state.personalCard!),
        state.personalSaved,
      ),
    };

    return Column(
      children: [
        ?widget.header?.call(lastFetched),
        if (kinds.length > 1)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.padding,
              vertical: context.halfPadding,
            ),
            child: SegmentedButton<TumCardKind>(
              segments: [
                ButtonSegment(
                  value: TumCardKind.student,
                  label: Text(context.tr("tumCardStudent")),
                ),
                ButtonSegment(
                  value: TumCardKind.personal,
                  label: Text(context.tr("tumCardEmployee")),
                ),
              ],
              selected: {selected},
              showSelectedIcon: false,
              onSelectionChanged: (selection) =>
                  setState(() => _selected = selection.first),
            ),
          ),
        information,
        if (card.barcodePayload case final payload?)
          BarCodeView(payload: payload),
      ],
    );
  }
}

Widget tumCardMessage(BuildContext context, {bool isEmployee = false}) {
  return Center(
    child: Text(
      isEmployee
          ? context.tr("tumCardUnavailable")
          : _semesterUnavailableMessage(context),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleLarge, // larger than bodyMedium
    ),
  );
}

String _semesterUnavailableMessage(BuildContext context) {
  final now = DateTime.now();

  // Sommersemester beginnt 01.04., Wintersemester beginnt 01.10.
  final startSummer = DateTime(now.year, 4, 1);
  final startWinter = DateTime(now.year, 10, 1);

  String message;
  String semesterStartDate;

  if (now.isBefore(startSummer)) {
    // Nächstes Semester ist Sommersemester
    semesterStartDate = "01.04.";
    message = context.tr("tumCardUnavailableSummer", args: [semesterStartDate]);
  } else if (now.isBefore(startWinter)) {
    // Nächstes Semester ist Wintersemester
    semesterStartDate = "01.10.";
    message = context.tr("tumCardUnavailableWinter", args: [semesterStartDate]);
  } else {
    // Nach 01.10., nächstes Semester ist wieder Sommersemester im nächsten Jahr
    semesterStartDate = "01.04."; // Optional: kann auch Jahr anhängen
    message = context.tr("tumCardUnavailableSummer", args: [semesterStartDate]);
  }

  return message;
}

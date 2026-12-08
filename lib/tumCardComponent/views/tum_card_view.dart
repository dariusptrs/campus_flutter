import 'package:campus_flutter/base/enums/error_handling_view_type.dart';
import 'package:campus_flutter/base/enums/role.dart';
import 'package:campus_flutter/base/errorHandling/error_handling_router.dart';
import 'package:campus_flutter/base/extensions/context.dart';
import 'package:campus_flutter/base/networking/apis/tumOnlineApi/tum_online_api_exception.dart';
import 'package:campus_flutter/personComponent/viewModel/profile_viewmodel.dart';
import 'package:campus_flutter/base/util/delayed_loading_indicator.dart';
import 'package:campus_flutter/base/util/last_updated_text.dart';
import 'package:campus_flutter/tumCardComponent/viewModel/tum_card_viewmodel.dart';
import 'package:campus_flutter/base/util/refresh_button.dart';
import 'package:campus_flutter/tumCardComponent/views/bar_code_view.dart';
import 'package:campus_flutter/tumCardComponent/views/information_view.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TumCardView extends ConsumerWidget {
  const TumCardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder(
      stream: ref.watch(tumCardViewModel).tumCard,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          if (snapshot.data!.isNotEmpty) {
            var data = snapshot.data!.first;
            final lastFetched = ref.read(tumCardViewModel).lastFetched.value;
            return Column(
              children: [
                _header(lastFetched, context, ref),
                InformationView(tumCard: data),
                if (data.libraryCode ?? data.libraryID case final payload?)
                  BarCodeView(payload: payload),
              ],
            );
          } else {
            return tumCardMessage(context, isEmployee: _isEmployeeOnly(ref));
          }
        } else if (snapshot.hasError) {
          // Until TUMonline serves cards to employees, they get "no
          // permission". Show the same notice as an empty card instead.
          if (_isEmployeeOnly(ref) && _isNoPermission(snapshot.error)) {
            return tumCardMessage(context, isEmployee: true);
          }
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

  /// `Profile.role` prefers student, so employee means employee-only.
  bool _isEmployeeOnly(WidgetRef ref) =>
      ref.read(profileViewModel).profile.valueOrNull?.role == Role.employee;

  bool _isNoPermission(Object? error) =>
      error is TumOnlineApiException &&
      error.tumOnlineApiExceptionType is TumOnlineApiExceptionNoPermission;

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

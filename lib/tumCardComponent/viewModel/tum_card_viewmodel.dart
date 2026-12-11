import 'package:campus_flutter/base/enums/role.dart';
import 'package:campus_flutter/base/networking/apis/tumOnlineApi/tum_online_api_exception.dart';
import 'package:campus_flutter/personComponent/model/profile/profile.dart';
import 'package:campus_flutter/personComponent/services/profile_service.dart';
import 'package:campus_flutter/tumCardComponent/model/personal_card.dart';
import 'package:campus_flutter/tumCardComponent/model/student_card.dart';
import 'package:campus_flutter/tumCardComponent/services/personal_card_service.dart';
import 'package:campus_flutter/tumCardComponent/services/student_card_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

final tumCardViewModel = Provider((ref) {
  final model = TumCardViewModel();
  ref.onDispose(model.dispose);
  return model;
});

typedef CardsFetcher<T> = Future<(DateTime?, List<T>)> Function(
  bool forcedRefresh,
);

/// The cards a person has. Empty when they have none right now.
class TumCardsState {
  const TumCardsState({
    this.studentCard,
    this.studentSaved,
    this.personalCard,
    this.personalSaved,
    this.isEmployeeOnly = false,
  });

  final StudentCard? studentCard;
  final DateTime? studentSaved;
  final PersonalCard? personalCard;
  final DateTime? personalSaved;

  /// Picks the "not available" message when there is no card.
  final bool isEmployeeOnly;

  bool get isEmpty => studentCard == null && personalCard == null;

  /// Photo for the home screen, preferring the StudentCard.
  String? get image => studentCard?.image ?? personalCard?.image;
}

class TumCardViewModel {
  TumCardViewModel({
    CardsFetcher<StudentCard>? fetchStudentCards,
    CardsFetcher<PersonalCard>? fetchPersonalCards,
    Future<Profile> Function()? fetchProfile,
    bool? personalCardsEnabled,
  }) : _fetchStudentCards =
           fetchStudentCards ?? StudentCardService.fetchStudentCards,
       _fetchPersonalCards =
           fetchPersonalCards ?? PersonalCardService.fetchPersonalCards,
       _fetchProfile = fetchProfile ?? _fetchCachedProfile,
       _personalCardsEnabled =
           personalCardsEnabled ?? PersonalCardService.enabled;

  final CardsFetcher<StudentCard> _fetchStudentCards;
  final CardsFetcher<PersonalCard> _fetchPersonalCards;
  final Future<Profile> Function() _fetchProfile;
  final bool _personalCardsEnabled;

  bool _disposed = false;

  /// `null` while loading. Errors only when no card can be shown.
  final BehaviorSubject<TumCardsState?> cards = BehaviorSubject.seeded(null);
  final BehaviorSubject<bool> isLoading = BehaviorSubject.seeded(false);

  static Future<Profile> _fetchCachedProfile() async =>
      (await ProfileService.fetchProfile(false)).$2;

  void dispose() {
    _disposed = true;
    cards.close();
    isLoading.close();
  }

  Future<void> fetch(bool forcedRefresh) async {
    if (_disposed) return;
    isLoading.add(true);
    // The StudentCard does not depend on the profile, so it is requested
    // exactly as before, in parallel with the profile lookup.
    final student = _Outcome.of(_fetchStudentCards(forcedRefresh));
    final profile = await _fetchProfile().then<Profile?>(
      (profile) => profile,
      onError: (Object _) => null,
    );
    final personal =
        _personalCardsEnabled && profile?.obfuscatedIDEmployee != null
        ? _Outcome.of(_fetchPersonalCards(forcedRefresh))
        : Future.value(_Outcome<PersonalCard>.none());
    final (studentOutcome, personalOutcome) = await (student, personal).wait;
    if (_disposed) return;
    _publish(profile, studentOutcome, personalOutcome);
    isLoading.add(false);
  }

  void _publish(
    Profile? profile,
    _Outcome<StudentCard> student,
    _Outcome<PersonalCard> personal,
  ) {
    final isEmployeeOnly = profile?.role == Role.employee;
    // Someone who is not enrolled has no StudentCard; TUMonline answers
    // "no permission" then, which is not an error for them.
    final studentError = isEmployeeOnly && _isNoPermission(student.error)
        ? null
        : student.error;
    final state = TumCardsState(
      studentCard: student.cards.firstOrNull,
      studentSaved: student.saved,
      personalCard: personal.cards.firstOrNull,
      personalSaved: personal.saved,
      isEmployeeOnly: isEmployeeOnly,
    );
    // A card that loaded is shown even if the other request failed.
    if (state.isEmpty && studentError != null) {
      cards.addError(studentError, student.stackTrace);
    } else if (state.isEmpty && personal.error != null) {
      cards.addError(personal.error!, personal.stackTrace);
    } else {
      cards.add(state);
    }
  }

  static bool _isNoPermission(Object? error) =>
      error is TumOnlineApiException &&
      error.tumOnlineApiExceptionType is TumOnlineApiExceptionNoPermission;
}

class _Outcome<T> {
  _Outcome.value(this.saved, this.cards) : error = null, stackTrace = null;

  _Outcome.error(this.error, this.stackTrace) : saved = null, cards = const [];

  _Outcome.none() : this.value(null, const []);

  final DateTime? saved;
  final List<T> cards;
  final Object? error;
  final StackTrace? stackTrace;

  static Future<_Outcome<T>> of<T>(Future<(DateTime?, List<T>)> request) {
    return request.then(
      (response) => _Outcome<T>.value(response.$1, response.$2),
      onError: (Object error, StackTrace stackTrace) =>
          _Outcome<T>.error(error, stackTrace),
    );
  }
}

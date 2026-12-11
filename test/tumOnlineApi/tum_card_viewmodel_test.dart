import 'package:campus_flutter/base/networking/apis/tumOnlineApi/tum_online_api_exception.dart';
import 'package:campus_flutter/personComponent/model/profile/profile.dart';
import 'package:campus_flutter/tumCardComponent/model/personal_card.dart';
import 'package:campus_flutter/tumCardComponent/model/student_card.dart';
import 'package:campus_flutter/tumCardComponent/viewModel/tum_card_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

final studentCard = StudentCard(
  id: 'S*1',
  name: 'Student',
  birthday: DateTime(2000),
  studyID: '03000001',
  chipID: 'chip',
  semester: '26W',
  validFrom: DateTime(2026, 10),
  validUntil: DateTime(2027, 3, 31),
  studies: [],
  image: 'student-photo',
);

final personalCard = PersonalCard(
  id: 'B*1',
  name: 'Employee',
  image: 'employee-photo',
);

final studentSaved = DateTime(2026, 12, 1);
final personalSaved = DateTime(2026, 12, 2);

final student = Profile(obfuscatedID: 'S*1', obfuscatedIDStudent: 'S*1');
final employee = Profile(obfuscatedID: 'B*1', obfuscatedIDEmployee: 'B*1');
final both = Profile(
  obfuscatedID: 'S*1',
  obfuscatedIDStudent: 'S*1',
  obfuscatedIDEmployee: 'B*1',
);

final noPermission = TumOnlineApiException(
  tumOnlineApiExceptionType: TumOnlineApiExceptionNoPermission(),
);

class _Calls {
  int student = 0;
  int personal = 0;
}

TumCardViewModel _viewModel({
  required _Calls calls,
  Object? profile,
  Object? studentResult,
  Object? personalResult,
  bool personalCardsEnabled = true,
}) {
  Future<T> answer<T>(Object? result) async {
    if (result is Exception || result is Error) throw result!;
    return result as T;
  }

  return TumCardViewModel(
    fetchProfile: () => answer<Profile>(profile),
    fetchStudentCards: (_) {
      calls.student++;
      return answer(studentResult ?? (studentSaved, [studentCard]));
    },
    fetchPersonalCards: (_) {
      calls.personal++;
      return answer(personalResult ?? (personalSaved, [personalCard]));
    },
    personalCardsEnabled: personalCardsEnabled,
  );
}

void main() {
  test('student: StudentCard only, PersonalCard endpoint not called', () async {
    final calls = _Calls();
    final model = _viewModel(calls: calls, profile: student);
    await model.fetch(false);

    final state = model.cards.value!;
    expect(state.studentCard, same(studentCard));
    expect(state.studentSaved, studentSaved);
    expect(state.personalCard, isNull);
    expect(state.isEmployeeOnly, isFalse);
    expect(state.image, 'student-photo');
    expect(calls.personal, 0);
    expect(model.isLoading.value, isFalse);
  });

  test(
    'employee: "no permission" on the StudentCard is not an error',
    () async {
      final calls = _Calls();
      final model = _viewModel(
        calls: calls,
        profile: employee,
        studentResult: noPermission,
      );
      await model.fetch(false);

      final state = model.cards.value!;
      expect(state.studentCard, isNull);
      expect(state.personalCard, same(personalCard));
      expect(state.personalSaved, personalSaved);
      expect(state.isEmployeeOnly, isTrue);
      expect(state.image, 'employee-photo');
    },
  );

  test('employee while the endpoint is disabled: empty, no error', () async {
    final calls = _Calls();
    final model = _viewModel(
      calls: calls,
      profile: employee,
      studentResult: noPermission,
      personalCardsEnabled: false,
    );
    await model.fetch(false);

    final state = model.cards.value!;
    expect(state.isEmpty, isTrue);
    expect(state.isEmployeeOnly, isTrue);
    expect(calls.personal, 0);
  });

  test('student assistant: both cards', () async {
    final model = _viewModel(calls: _Calls(), profile: both);
    await model.fetch(false);

    final state = model.cards.value!;
    expect(state.studentCard, same(studentCard));
    expect(state.personalCard, same(personalCard));
    expect(state.isEmployeeOnly, isFalse);
  });

  test('student: "no permission" stays an error, as before', () async {
    final model = _viewModel(
      calls: _Calls(),
      profile: student,
      studentResult: noPermission,
    );
    await model.fetch(false);

    expect(model.cards.hasError, isTrue);
    expect(model.cards.error, same(noPermission));
    expect(model.isLoading.value, isFalse);
  });

  test(
    'profile failure: StudentCard as before, no PersonalCard call',
    () async {
      final calls = _Calls();
      final model = _viewModel(
        calls: calls,
        profile: Exception('profile down'),
      );
      await model.fetch(false);

      expect(model.cards.value!.studentCard, same(studentCard));
      expect(calls.personal, 0);
    },
  );

  test('a card that loaded is shown when the other request fails', () async {
    final model = _viewModel(
      calls: _Calls(),
      profile: both,
      personalResult: Exception('PersonalCard down'),
    );
    await model.fetch(false);

    final state = model.cards.value!;
    expect(state.studentCard, same(studentCard));
    expect(state.personalCard, isNull);
  });

  test('PersonalCard error surfaces when there is no card at all', () async {
    final failure = Exception('PersonalCard down');
    final model = _viewModel(
      calls: _Calls(),
      profile: employee,
      studentResult: noPermission,
      personalResult: failure,
    );
    await model.fetch(false);

    expect(model.cards.error, same(failure));
  });
}

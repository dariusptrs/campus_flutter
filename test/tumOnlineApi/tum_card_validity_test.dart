import 'package:campus_flutter/tumCardComponent/model/personal_card.dart';
import 'package:campus_flutter/tumCardComponent/model/student_card.dart';
import 'package:campus_flutter/tumCardComponent/model/tum_card.dart';
import 'package:flutter_test/flutter_test.dart';

StudentCard cardWithDates(DateTime start, DateTime end) => StudentCard(
  id: 'test',
  name: 'Test Student',
  birthday: DateTime(2000),
  studyID: '123',
  chipID: 'chip',
  semester: 'Test semester',
  validFrom: start,
  validUntil: end,
  studies: [],
  image: '',
);

void main() {
  test('validity includes both boundaries and rejects dates outside them', () {
    final start = DateTime(2026, 10, 1);
    final end = DateTime(2027, 3, 31, 23, 59, 59);
    final card = cardWithDates(start, end);
    expect(
      card.validityAt(start.subtract(const Duration(microseconds: 1))),
      TumCardValidity.notYetValid,
    );
    expect(card.validityAt(start), TumCardValidity.current);
    expect(card.validityAt(end), TumCardValidity.current);
    expect(
      card.validityAt(end.add(const Duration(microseconds: 1))),
      TumCardValidity.expired,
    );
  });

  test('reversed validity dates can never produce a current card', () {
    final card = cardWithDates(DateTime(2027), DateTime(2026));
    for (final year in [2025, 2026, 2027, 2028]) {
      expect(card.validityAt(DateTime(year)), TumCardValidity.invalid);
    }
  });

  test('PersonalCard without end date stays current after its start', () {
    final start = DateTime(2026, 10, 1);
    final card = PersonalCard(
      id: 'test',
      name: 'Test Employee',
      validFrom: start,
      image: '',
    );
    expect(
      card.validityAt(start.subtract(const Duration(microseconds: 1))),
      TumCardValidity.notYetValid,
    );
    expect(card.validityAt(start), TumCardValidity.current);
    expect(card.validityAt(DateTime(2100)), TumCardValidity.current);
  });

  test('missing dates are open-ended', () {
    for (final year in [1970, 2026, 2100]) {
      expect(TumCardValidity.at(DateTime(year)), TumCardValidity.current);
    }
    final end = DateTime(2027, 3, 31);
    expect(
      TumCardValidity.at(DateTime(1970), validUntil: end),
      TumCardValidity.current,
    );
    expect(
      TumCardValidity.at(
        end.add(const Duration(microseconds: 1)),
        validUntil: end,
      ),
      TumCardValidity.expired,
    );
  });
}

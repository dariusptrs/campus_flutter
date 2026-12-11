import 'package:campus_flutter/tumCardComponent/model/personal_card.dart';
import 'package:campus_flutter/tumCardComponent/model/tum_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/xml_decoder.dart';

void main() {
  group('PersonalCards XML decoding', () {
    test('decodes organisation units and has no end date', () {
      const xml = '''
<rowset>
  <card>
    <obfuscated_id>B*666666</obfuscated_id>
    <name>Erika Musterfrau</name>
    <bibliothekskennung>EMP666</bibliothekskennung>
    <chip_id_prime>CHIP-666</chip_id_prime>
    <gueltig_ab>2020-01-01 00:00:00</gueltig_ab>
    <foto>IMAGE6==</foto>
    <gruppe>
      <org>Chair of Software Engineering</org>
      <kennung>TUINI01</kennung>
      <org_nr>12345</org_nr>
    </gruppe>
    <gruppe>
      <org>School of Computation, Information and Technology</org>
      <kennung>TUS1000</kennung>
      <org_nr>67890</org_nr>
    </gruppe>
  </card>
</rowset>
''';
      final card = PersonalCards.fromJson(tumXmlToJson(xml)).cards.single;

      expect(card.id, 'B*666666');
      expect(card.name, 'Erika Musterfrau');
      expect(card.image, 'IMAGE6==');
      expect(card.chipID, 'CHIP-666');
      expect(card.validFrom, DateTime.parse('2020-01-01 00:00:00'));
      expect(card.barcodePayload, 'EMP666');
      expect(card.organisations.map((o) => o.name), [
        'Chair of Software Engineering',
        'School of Computation, Information and Technology',
      ]);
      expect(card.organisations.first.id, 'TUINI01');
      expect(card.organisations.first.number, '12345');
      expect(card.validityAt(DateTime(2100)), TumCardValidity.current);
      expect(
        card.validityAt(DateTime(2019, 12, 31)),
        TumCardValidity.notYetValid,
      );
    });

    test('single gruppe without optional fields decodes as list of one', () {
      const xml = '''
<rowset>
  <card>
    <obfuscated_id>B*777777</obfuscated_id>
    <name>Minimal Employee</name>
    <foto>IMAGE7==</foto>
    <gruppe>
      <org>Chair of Software Engineering</org>
    </gruppe>
  </card>
</rowset>
''';
      final card = PersonalCards.fromJson(tumXmlToJson(xml)).cards.single;

      expect(card.organisations.single.name, 'Chair of Software Engineering');
      expect(card.chipID, isNull);
      expect(card.validFrom, isNull);
      expect(card.barcodePayload, isNull);
      expect(card.validityAt(DateTime(1970)), TumCardValidity.current);
    });

    test('barcode falls back to the library number, like the StudentCard', () {
      const xml = '''
<rowset>
  <card>
    <obfuscated_id>B*888888</obfuscated_id>
    <name>Library Employee</name>
    <foto>IMAGE8==</foto>
    <bibliotheksnummer>OLD888</bibliotheksnummer>
  </card>
</rowset>
''';
      final card = PersonalCards.fromJson(tumXmlToJson(xml)).cards.single;

      expect(card.libraryID, 'OLD888');
      expect(card.barcodePayload, 'OLD888');
    });

    test('returns empty list when the person has no active employment', () {
      final cards = PersonalCards.fromJson(tumXmlToJson('<rowset/>')).cards;

      expect(cards, isEmpty);
    });
  });
}

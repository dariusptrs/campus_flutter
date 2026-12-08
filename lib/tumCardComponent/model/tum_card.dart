import 'package:campus_flutter/personComponent/model/personDetails/organisation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'tum_card.g.dart';

/// The digital TUM Card from `wbservicesbasic.tumCard`.
///
/// One card per person. Which sections are present depends on the person's
/// roles: students carry `matrikelnummer`, `semester`, `studium` and a
/// `gueltig_bis`; employees carry one or more organisation units (`gruppe`,
/// same structure as in `wbservicesbasic.personenDetails`) and have no end
/// date. A person who is both gets one card with both sections.
@JsonSerializable()
class TumCard {
  @JsonKey(name: "obfuscated_id")
  final String id;

  final String name;

  @JsonKey(name: "geburtsdatum")
  final DateTime? birthday;

  @JsonKey(name: "matrikelnummer")
  final String? studyID;

  @JsonKey(name: "bibliotheksnummer")
  final String? libraryID;

  @JsonKey(name: "bibliothekskennung")
  final String? libraryCode;

  @JsonKey(name: "chip_id_prime")
  final String? chipID;

  final String? semester;

  @JsonKey(name: "gueltig_ab")
  final DateTime? validFrom;

  @JsonKey(name: "gueltig_bis")
  final DateTime? validUntil;

  @JsonKey(name: "studium", defaultValue: [])
  final List<Subject> studies;

  @JsonKey(name: "gruppe", defaultValue: [])
  final List<Organisation> organisations;

  @JsonKey(name: "foto")
  final String image;

  TumCard({
    required this.id,
    required this.name,
    this.birthday,
    this.studyID,
    this.libraryID,
    this.libraryCode,
    this.chipID,
    this.semester,
    this.validFrom,
    this.validUntil,
    this.studies = const [],
    this.organisations = const [],
    required this.image,
  });

  bool get isStudent => studyID != null;

  bool get isEmployee => organisations.isNotEmpty;

  /// Missing dates are open-ended: an employee card without `gueltig_bis`
  /// stays valid until TUMonline stops returning it.
  TumCardValidity validityAt(DateTime now) {
    final from = validFrom;
    final until = validUntil;
    if (from != null && until != null && until.isBefore(from)) {
      return TumCardValidity.invalid;
    }
    if (from != null && now.isBefore(from)) return TumCardValidity.notYetValid;
    if (until != null && now.isAfter(until)) return TumCardValidity.expired;
    return TumCardValidity.current;
  }

  factory TumCard.fromJson(Map<String, dynamic> json) =>
      _$TumCardFromJson(json);

  Map<String, dynamic> toJson() => _$TumCardToJson(this);
}

@JsonSerializable()
class Subject {
  final String name;
  @JsonKey(name: "abschluss")
  final String degree;
  @JsonKey(name: "abschluss_kurz")
  final String? degreeShort;
  @JsonKey(name: "identifikator")
  final String id;

  Subject({
    required this.name,
    required this.degree,
    this.degreeShort,
    required this.id,
  });

  factory Subject.fromJson(Map<String, dynamic> json) =>
      _$SubjectFromJson(json);

  Map<String, dynamic> toJson() => _$SubjectToJson(this);
}

@JsonSerializable()
class TumCards {
  @JsonKey(name: "card", defaultValue: [])
  final List<TumCard> cards;

  TumCards({required this.cards});

  factory TumCards.fromJson(Map<String, dynamic> json) =>
      _$TumCardsFromJson(json);

  Map<String, dynamic> toJson() => _$TumCardsToJson(this);
}

enum TumCardValidity { current, notYetValid, expired, invalid }

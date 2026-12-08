// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tum_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TumCard _$TumCardFromJson(Map<String, dynamic> json) => TumCard(
  id: json['obfuscated_id'] as String,
  name: json['name'] as String,
  birthday: json['geburtsdatum'] == null
      ? null
      : DateTime.parse(json['geburtsdatum'] as String),
  studyID: json['matrikelnummer'] as String?,
  libraryID: json['bibliotheksnummer'] as String?,
  libraryCode: json['bibliothekskennung'] as String?,
  chipID: json['chip_id_prime'] as String?,
  semester: json['semester'] as String?,
  validFrom: json['gueltig_ab'] == null
      ? null
      : DateTime.parse(json['gueltig_ab'] as String),
  validUntil: json['gueltig_bis'] == null
      ? null
      : DateTime.parse(json['gueltig_bis'] as String),
  studies:
      (json['studium'] as List<dynamic>?)
          ?.map((e) => Subject.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  organisations:
      (json['gruppe'] as List<dynamic>?)
          ?.map((e) => Organisation.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  image: json['foto'] as String,
);

Map<String, dynamic> _$TumCardToJson(TumCard instance) => <String, dynamic>{
  'obfuscated_id': instance.id,
  'name': instance.name,
  'geburtsdatum': instance.birthday?.toIso8601String(),
  'matrikelnummer': instance.studyID,
  'bibliotheksnummer': instance.libraryID,
  'bibliothekskennung': instance.libraryCode,
  'chip_id_prime': instance.chipID,
  'semester': instance.semester,
  'gueltig_ab': instance.validFrom?.toIso8601String(),
  'gueltig_bis': instance.validUntil?.toIso8601String(),
  'studium': instance.studies,
  'gruppe': instance.organisations,
  'foto': instance.image,
};

Subject _$SubjectFromJson(Map<String, dynamic> json) => Subject(
  name: json['name'] as String,
  degree: json['abschluss'] as String,
  degreeShort: json['abschluss_kurz'] as String?,
  id: json['identifikator'] as String,
);

Map<String, dynamic> _$SubjectToJson(Subject instance) => <String, dynamic>{
  'name': instance.name,
  'abschluss': instance.degree,
  'abschluss_kurz': instance.degreeShort,
  'identifikator': instance.id,
};

TumCards _$TumCardsFromJson(Map<String, dynamic> json) => TumCards(
  cards:
      (json['card'] as List<dynamic>?)
          ?.map((e) => TumCard.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
);

Map<String, dynamic> _$TumCardsToJson(TumCards instance) => <String, dynamic>{
  'card': instance.cards,
};

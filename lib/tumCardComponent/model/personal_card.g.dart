// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personal_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersonalCard _$PersonalCardFromJson(Map<String, dynamic> json) => PersonalCard(
  id: json['obfuscated_id'] as String,
  name: json['name'] as String,
  libraryID: json['bibliotheksnummer'] as String?,
  libraryCode: json['bibliothekskennung'] as String?,
  chipID: json['chip_id_prime'] as String?,
  validFrom: json['gueltig_ab'] == null
      ? null
      : DateTime.parse(json['gueltig_ab'] as String),
  organisations:
      (json['gruppe'] as List<dynamic>?)
          ?.map((e) => Organisation.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  image: json['foto'] as String,
);

Map<String, dynamic> _$PersonalCardToJson(PersonalCard instance) =>
    <String, dynamic>{
      'obfuscated_id': instance.id,
      'name': instance.name,
      'bibliotheksnummer': instance.libraryID,
      'bibliothekskennung': instance.libraryCode,
      'chip_id_prime': instance.chipID,
      'gueltig_ab': instance.validFrom?.toIso8601String(),
      'gruppe': instance.organisations,
      'foto': instance.image,
    };

PersonalCards _$PersonalCardsFromJson(Map<String, dynamic> json) =>
    PersonalCards(
      cards:
          (json['card'] as List<dynamic>?)
              ?.map((e) => PersonalCard.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

Map<String, dynamic> _$PersonalCardsToJson(PersonalCards instance) =>
    <String, dynamic>{'card': instance.cards};

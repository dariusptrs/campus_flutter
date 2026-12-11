import 'package:campus_flutter/personComponent/model/personDetails/organisation.dart';
import 'package:campus_flutter/tumCardComponent/model/tum_card.dart';
import 'package:json_annotation/json_annotation.dart';

part 'personal_card.g.dart';

/// The digital PersonalCard (TUM's employee card), from its own TUMonline function so that the
/// StudentCard response (`wbservicesbasic.tumCard`) stays unchanged.
///
/// Organisation units use the same `<gruppe>` structure as
/// `wbservicesbasic.personenDetails`. There is no end date: the card is valid
/// for as long as TUMonline returns it.
@JsonSerializable()
class PersonalCard implements TumCard {
  @JsonKey(name: "obfuscated_id")
  final String id;

  @override
  final String name;

  @JsonKey(name: "bibliotheksnummer")
  final String? libraryID;

  @JsonKey(name: "bibliothekskennung")
  final String? libraryCode;

  @JsonKey(name: "chip_id_prime")
  final String? chipID;

  @JsonKey(name: "gueltig_ab")
  final DateTime? validFrom;

  /// Primary unit first.
  @JsonKey(name: "gruppe", defaultValue: [])
  final List<Organisation> organisations;

  @override
  @JsonKey(name: "foto")
  final String image;

  PersonalCard({
    required this.id,
    required this.name,
    this.libraryID,
    this.libraryCode,
    this.chipID,
    this.validFrom,
    this.organisations = const [],
    required this.image,
  });

  @override
  String? get barcodePayload => libraryCode ?? libraryID;

  @override
  TumCardValidity validityAt(DateTime now) =>
      TumCardValidity.at(now, validFrom: validFrom);

  factory PersonalCard.fromJson(Map<String, dynamic> json) =>
      _$PersonalCardFromJson(json);

  Map<String, dynamic> toJson() => _$PersonalCardToJson(this);
}

@JsonSerializable()
class PersonalCards {
  @JsonKey(name: "card", defaultValue: [])
  final List<PersonalCard> cards;

  PersonalCards({required this.cards});

  factory PersonalCards.fromJson(Map<String, dynamic> json) =>
      _$PersonalCardsFromJson(json);

  Map<String, dynamic> toJson() => _$PersonalCardsToJson(this);
}

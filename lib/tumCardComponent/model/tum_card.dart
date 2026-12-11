/// What every digital card in the TUM Card sheet has in common.
///
/// Students get a [StudentCard] from `wbservicesbasic.tumCard`, employees a
/// [PersonalCard] from a separate TUMonline function. Someone with both roles
/// (e.g. a student assistant) has both cards.
abstract interface class TumCard {
  String get name;

  /// Base64-encoded photo.
  String get image;

  /// Library account shown as barcode, if the card has one.
  String? get barcodePayload;

  TumCardValidity validityAt(DateTime now);
}

enum TumCardValidity {
  current,
  notYetValid,
  expired,
  invalid;

  /// Missing dates are open-ended: a card without [validUntil] stays valid
  /// until TUMonline stops returning it.
  static TumCardValidity at(
    DateTime now, {
    DateTime? validFrom,
    DateTime? validUntil,
  }) {
    if (validFrom != null &&
        validUntil != null &&
        validUntil.isBefore(validFrom)) {
      return TumCardValidity.invalid;
    }
    if (validFrom != null && now.isBefore(validFrom)) {
      return TumCardValidity.notYetValid;
    }
    if (validUntil != null && now.isAfter(validUntil)) {
      return TumCardValidity.expired;
    }
    return TumCardValidity.current;
  }
}

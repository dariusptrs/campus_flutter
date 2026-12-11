import 'package:campus_flutter/base/extensions/base_64_decode_image_data.dart';
import 'package:campus_flutter/base/util/card_with_padding.dart';
import 'package:campus_flutter/tumCardComponent/model/tum_card.dart';
import 'package:campus_flutter/tumCardComponent/views/tum_card_validity_badge.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Layout shared by the StudentCard and the PersonalCard: logo and title,
/// photo, name, the card's own [details], validity and the VALID badge.
class TumCardLayout extends StatelessWidget {
  const TumCardLayout({
    super.key,
    required this.card,
    required this.title,
    required this.details,
    this.validUntil,
  });

  /// Study programs and organisation units each show at most this many.
  static const maxListedEntries = 4;

  final TumCard card;
  final String title;
  final List<Widget> details;

  /// Shown as "Valid until"; cards without an end date leave it out.
  final DateTime? validUntil;

  @override
  Widget build(BuildContext context) {
    return CardWithPadding(
      child: Column(
        children: [
          const Padding(padding: EdgeInsets.symmetric(vertical: 5.0)),
          _titleLogo(context),
          const Padding(padding: EdgeInsets.symmetric(vertical: 10.0)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _profileImage(),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 10.0)),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _name(context),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 5.0)),
                    ...details,
                  ],
                ),
              ),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 5.0)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (validUntil case final validUntil?) ...[
                Expanded(child: _validUntil(context, validUntil)),
                const SizedBox(width: 12),
              ] else
                const Spacer(),
              TumCardValidityBadge(tumCard: card),
            ],
          ),
        ],
      ),
    );
  }

  Widget _titleLogo(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 1, // 1/3 of the width
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: _tumLogo(context),
            ),
          ),
        ),
        Expanded(
          flex: 2, // 2/3 of the width
          child: Center(child: _title(context)),
        ),
      ],
    );
  }

  Widget _tumLogo(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Image.asset(
      isDark
          ? 'assets/images/logos/tum-logo-white.png'
          : 'assets/images/logos/tum-logo-blue.png',
      fit: BoxFit.contain,
      height: 25,
    );
  }

  Widget _profileImage() {
    return Expanded(
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(4.0)),
        child: Image(
          image: Image.memory(base64DecodeImageData(card.image)).image,
        ),
      ),
    );
  }

  Widget _title(BuildContext context) {
    // Longer titles (e.g. "Beschäftigtenausweis") shrink instead of wrapping.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge
            ?.apply(color: Theme.of(context).colorScheme.onSurface),
      ),
    );
  }

  Widget _name(BuildContext context) {
    return Text(
      card.name,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
    );
  }

  Widget _validUntil(BuildContext context, DateTime validUntil) {
    return Text(
      "${context.tr("validUntil")}: ${DateFormat("dd.MM.yyyy", "de").format(validUntil)}",
      style: Theme.of(context).textTheme.bodyLarge
          ?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

/// A "Label: value" line in a card's details.
class TumCardInfoRow extends StatelessWidget {
  const TumCardInfoRow({
    super.key,
    required this.title,
    required this.information,
  });

  final String title;
  final String information;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            "$title:",
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(flex: 3, child: Text(information)),
      ],
    );
  }
}

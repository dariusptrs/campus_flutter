import 'package:campus_flutter/tumCardComponent/model/personal_card.dart';
import 'package:campus_flutter/tumCardComponent/views/tum_card_layout.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

class PersonalCardInformationView extends StatelessWidget {
  const PersonalCardInformationView({super.key, required this.personalCard});

  final PersonalCard personalCard;

  @override
  Widget build(BuildContext context) {
    // No "Valid until": the card is valid as long as TUMonline returns it.
    return TumCardLayout(
      card: personalCard,
      title: context.tr("personalCard"),
      details: [
        for (final organisation
            in personalCard.organisations
                .map((organisation) => organisation.name)
                .nonNulls
                .take(TumCardLayout.maxListedEntries))
          Text(organisation),
      ],
    );
  }
}

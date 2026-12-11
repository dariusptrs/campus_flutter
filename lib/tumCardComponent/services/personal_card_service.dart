import 'package:campus_flutter/base/networking/apis/tumOnlineApi/tum_online_api.dart';
import 'package:campus_flutter/base/networking/apis/tumOnlineApi/tum_online_api_exception.dart';
import 'package:campus_flutter/base/networking/apis/tumOnlineApi/tum_online_api_endpoint.dart';
import 'package:campus_flutter/base/networking/base/rest_client.dart';
import 'package:campus_flutter/main.dart';
import 'package:campus_flutter/tumCardComponent/model/personal_card.dart';

class PersonalCardService {
  /// Off until TUMonline ships the PersonalCard function, so released apps
  /// never call a function that does not exist. Try it against a TUMonline
  /// test system with `--dart-define=PERSONAL_CARD=true`; once TUMonline
  /// ships, set the final name in [TumOnlineApi.personalCardSlug] and turn
  /// this on by default.
  static const enabled = bool.fromEnvironment("PERSONAL_CARD");

  static Future<(DateTime?, List<PersonalCard>)> fetchPersonalCards(
    bool forcedRefresh,
  ) async {
    RestClient restClient = getIt<RestClient>();
    final response = await restClient
        .getWithException<PersonalCards, TumOnlineApi, TumOnlineApiException>(
          TumOnlineApi(TumOnlineEndpointPersonalCard()),
          PersonalCards.fromJson,
          TumOnlineApiException.fromJson,
          forcedRefresh,
        );

    return (response.saved, response.data.cards);
  }
}

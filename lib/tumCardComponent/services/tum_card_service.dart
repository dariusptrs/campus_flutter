import 'package:campus_flutter/base/networking/apis/tumOnlineApi/tum_online_api.dart';
import 'package:campus_flutter/base/networking/apis/tumOnlineApi/tum_online_api_exception.dart';
import 'package:campus_flutter/base/networking/apis/tumOnlineApi/tum_online_api_endpoint.dart';
import 'package:campus_flutter/base/networking/base/rest_client.dart';
import 'package:campus_flutter/main.dart';
import 'package:campus_flutter/tumCardComponent/model/tum_card.dart';

class TumCardService {
  static Future<(DateTime?, List<TumCard>)> fetchTumCard(
    bool forcedRefresh,
  ) async {
    RestClient restClient = getIt<RestClient>();
    final response = await restClient
        .getWithException<TumCards, TumOnlineApi, TumOnlineApiException>(
          TumOnlineApi(TumOnlineEndpointTumCard()),
          TumCards.fromJson,
          TumOnlineApiException.fromJson,
          forcedRefresh,
        );

    return (response.saved, response.data.cards);
  }
}

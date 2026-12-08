import 'package:campus_flutter/tumCardComponent/model/tum_card.dart';
import 'package:campus_flutter/tumCardComponent/services/tum_card_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

final tumCardViewModel = Provider((ref) {
  final model = TumCardViewModel();
  ref.onDispose(model.dispose);
  return model;
});

class TumCardViewModel {
  bool _disposed = false;
  BehaviorSubject<List<TumCard>?> tumCard = BehaviorSubject.seeded(null);
  BehaviorSubject<DateTime?> lastFetched = BehaviorSubject.seeded(null);
  final BehaviorSubject<bool> isLoading = BehaviorSubject.seeded(false);

  void dispose() {
    _disposed = true;
    tumCard.close();
    lastFetched.close();
    isLoading.close();
  }

  Future fetch(bool forcedRefresh) async {
    if (_disposed) return;
    isLoading.add(true);
    return TumCardService.fetchTumCard(forcedRefresh).then(
      (response) {
        if (_disposed) return;
        tumCard.add(response.$2);
        lastFetched.add(response.$1);
        isLoading.add(false);
      },
      onError: (Object error, StackTrace stack) {
        if (_disposed) return;
        isLoading.add(false);
        tumCard.addError(error, stack);
      },
    );
  }
}

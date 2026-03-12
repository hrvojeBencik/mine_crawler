import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/subscription_status.dart';
import '../../domain/repositories/subscription_repository.dart';
import 'subscription_event.dart';
import 'subscription_state.dart';

@injectable
class SubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState> {
  final SubscriptionRepository _repository;

  SubscriptionBloc(this._repository)
    : super(const SubscriptionState.initial()) {
    on<LoadSubscription>(_onLoad);
    on<PurchaseSubscription>(_onPurchase);
    on<RestorePurchases>(_onRestore);
    on<DevOverrideSubscription>(_onDevOverride);
  }

  Future<void> _onLoad(
    LoadSubscription event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(const SubscriptionState.loading());
    try {
      final status = await _repository.getSubscriptionStatus();
      final offerings = await _repository.getOfferings();
      emit(SubscriptionState.loaded(status: status, offerings: offerings));
    } catch (e) {
      emit(SubscriptionState.error(e.toString()));
    }
  }

  Future<void> _onPurchase(
    PurchaseSubscription event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(const SubscriptionState.purchasing());
    try {
      final status = await _repository.purchaseSubscription(event.offeringId);
      final offerings = await _repository.getOfferings();
      emit(SubscriptionState.loaded(status: status, offerings: offerings));
    } catch (e) {
      emit(SubscriptionState.error(e.toString()));
      add(const SubscriptionEvent.load());
    }
  }

  Future<void> _onRestore(
    RestorePurchases event,
    Emitter<SubscriptionState> emit,
  ) async {
    emit(const SubscriptionState.loading());
    try {
      final status = await _repository.restorePurchases();
      final offerings = await _repository.getOfferings();
      emit(SubscriptionState.loaded(status: status, offerings: offerings));
    } catch (e) {
      emit(SubscriptionState.error(e.toString()));
      add(const SubscriptionEvent.load());
    }
  }

  void _onDevOverride(
    DevOverrideSubscription event,
    Emitter<SubscriptionState> emit,
  ) {
    if (!kDebugMode) return;
    final status = SubscriptionStatus(
      tier: event.isPremium ? SubscriptionTier.premium : SubscriptionTier.free,
    );
    emit(SubscriptionState.loaded(status: status, offerings: const []));
  }
}

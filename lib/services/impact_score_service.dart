import '../models/impact_score_model.dart';
import 'notification_service.dart';

class ImpactScoreService {
  // Dados pré-carregados para demonstração
  static int _donatedItems = 23;
  static int _completedDeliveries = 3;
  static int _ongsSupported = 4;

  static ImpactScoreModel get currentScore => ImpactScoreModel(
        donatedItems: _donatedItems,
        completedDeliveries: _completedDeliveries,
        ongsSupported: _ongsSupported,
      );

  static void addDonation({required int quantity}) {
    _donatedItems += quantity;
    _ongsSupported++;
  }

  static void addDelivery() {
    _completedDeliveries++;
    NotificationService.simulate(NotificationType.impactScoreUpdated);
  }
}

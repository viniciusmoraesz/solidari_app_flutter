import '../models/donation_model.dart';
import 'notification_service.dart';
import 'impact_score_service.dart';

class DonationService {
  static final List<DonationModel> _donations = _sampleDonations();

  static List<DonationModel> get donations => List.unmodifiable(_donations);

  static DonationModel createDonation({
    required String category,
    required int quantity,
    required String ongName,
    String address = '',
  }) {
    final id = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    final donation = DonationModel(
      id: id,
      category: category,
      quantity: quantity,
      ongName: ongName,
      status: DonationStatus.received,
      createdAt: DateTime.now(),
      address: address,
    );
    _donations.insert(0, donation);
    NotificationService.simulate(NotificationType.donationReceived);
    ImpactScoreService.addDonation(quantity: quantity);
    return donation;
  }

  static void advanceStatus(String donationId) {
    final idx = _donations.indexWhere((d) => d.id == donationId);
    if (idx == -1) return;

    final current = _donations[idx];
    final next = switch (current.status) {
      DonationStatus.received => DonationStatus.sorting,
      DonationStatus.sorting => DonationStatus.inTransit,
      DonationStatus.inTransit => DonationStatus.delivered,
      DonationStatus.delivered => null,
    };
    if (next == null) return;

    _donations[idx] = current.copyWith(status: next);

    final notifType = switch (next) {
      DonationStatus.inTransit => NotificationType.donationInTransit,
      DonationStatus.delivered => NotificationType.donationDelivered,
      _ => NotificationType.donationReceived,
    };
    NotificationService.simulate(notifType);

    if (next == DonationStatus.delivered) {
      ImpactScoreService.addDelivery();
    }
  }

  static List<DonationModel> _sampleDonations() => [
        DonationModel(
          id: '4891237',
          category: 'Alimentos',
          quantity: 5,
          ongName: 'ONG Esperança',
          status: DonationStatus.delivered,
          createdAt: DateTime.now().subtract(const Duration(days: 7)),
        ),
        DonationModel(
          id: '3721048',
          category: 'Roupas',
          quantity: 3,
          ongName: 'Roupa e Vida',
          status: DonationStatus.inTransit,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ];
}

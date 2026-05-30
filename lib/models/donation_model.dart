enum DonationStatus { received, sorting, inTransit, delivered }

class DonationModel {
  const DonationModel({
    required this.id,
    required this.category,
    required this.quantity,
    required this.ongName,
    required this.status,
    required this.createdAt,
    this.address = '',
  });

  final String id;
  final String category;
  final int quantity;
  final String ongName;
  final DonationStatus status;
  final DateTime createdAt;
  final String address;

  String get qrData => 'SOLIDARI-$id';

  String get statusLabel => switch (status) {
        DonationStatus.received => 'Recebido',
        DonationStatus.sorting => 'Em Triagem',
        DonationStatus.inTransit => 'Em Transporte',
        DonationStatus.delivered => 'Entregue',
      };

  String get statusEmoji => switch (status) {
        DonationStatus.received => '📦',
        DonationStatus.sorting => '🔍',
        DonationStatus.inTransit => '🚚',
        DonationStatus.delivered => '❤️',
      };

  DonationModel copyWith({DonationStatus? status}) {
    return DonationModel(
      id: id,
      category: category,
      quantity: quantity,
      ongName: ongName,
      status: status ?? this.status,
      createdAt: createdAt,
      address: address,
    );
  }
}

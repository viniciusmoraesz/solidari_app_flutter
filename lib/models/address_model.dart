class AddressModel {
  const AddressModel({
    required this.cep,
    required this.street,
    required this.neighborhood,
    required this.city,
    required this.state,
    this.complement = '',
  });

  final String cep;
  final String street;
  final String neighborhood;
  final String city;
  final String state;
  final String complement;

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      cep: json['cep'] as String? ?? '',
      street: json['logradouro'] as String? ?? '',
      neighborhood: json['bairro'] as String? ?? '',
      city: json['localidade'] as String? ?? '',
      state: json['uf'] as String? ?? '',
      complement: json['complemento'] as String? ?? '',
    );
  }

  String get fullAddress {
    final parts = <String>[];
    if (street.isNotEmpty) parts.add(street);
    if (neighborhood.isNotEmpty) parts.add(neighborhood);
    if (city.isNotEmpty || state.isNotEmpty) {
      parts.add([city, state].where((s) => s.isNotEmpty).join('/'));
    }
    return parts.join(', ');
  }
}

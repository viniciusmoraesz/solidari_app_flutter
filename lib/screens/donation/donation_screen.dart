import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../theme/app_colors.dart' as colors;
import '../../models/ong_model.dart';
import '../../models/donation_model.dart';
import '../../services/donation_service.dart';
import '../../services/ong_service.dart';
import '../../services/viacep_service.dart';

class DonationScreen extends StatefulWidget {
  const DonationScreen({super.key});

  @override
  State<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends State<DonationScreen> {
  String _selectedCategory = 'Alimentos';
  int _quantity = 1;
  OngModel? _selectedOng;
  bool _showQr = false;
  DonationModel? _createdDonation;

  List<OngModel> _ongs = [];
  bool _loadingOngs = true;

  final _cepController = TextEditingController();
  bool _searchingCep = false;
  String _cepError = '';
  String _resolvedAddress = '';

  final _ongService = OngService();
  final _viaCepService = ViaCepService();

  @override
  void initState() {
    super.initState();
    _loadOngs();
  }

  @override
  void dispose() {
    _cepController.dispose();
    super.dispose();
  }

  Future<void> _loadOngs() async {
    final ongs = await _ongService.getOngs();
    if (!mounted) return;
    setState(() {
      _ongs = ongs;
      _selectedOng = ongs.isNotEmpty ? ongs.first : null;
      _loadingOngs = false;
    });
  }

  Future<void> _searchCep() async {
    final cep = _cepController.text;
    if (!ViaCepService.isValidCep(cep)) {
      setState(() => _cepError = 'CEP inválido. Digite 8 dígitos.');
      return;
    }
    setState(() {
      _searchingCep = true;
      _cepError = '';
    });
    try {
      final address = await _viaCepService.searchByCep(cep);
      if (!mounted) return;
      setState(() {
        _resolvedAddress = address.fullAddress;
        _searchingCep = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cepError = e.toString().replaceAll('Exception: ', '');
        _searchingCep = false;
      });
    }
  }

  void _confirmDonation() {
    if (_selectedOng == null) return;
    final donation = DonationService.createDonation(
      category: _selectedCategory,
      quantity: _quantity,
      ongName: _selectedOng!.name,
      address: _resolvedAddress,
    );
    setState(() {
      _createdDonation = donation;
      _showQr = true;
    });
  }

  void _advanceStatus() {
    if (_createdDonation == null) return;
    DonationService.advanceStatus(_createdDonation!.id);
    setState(() {
      _createdDonation = DonationService.donations
          .firstWhere((d) => d.id == _createdDonation!.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.backgroundStart, colors.backgroundEnd],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: _showQr ? _buildQrView() : _buildForm(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back,
                color: colors.greenDark,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Nova Doação',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: colors.greenDark,
              fontFamily: 'Nunito',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionCard(
            title: 'Categoria',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: OngModel.categories.map((cat) {
                final selected = cat == _selectedCategory;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? colors.greenDark : colors.cardBackground,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      cat,
                      style: TextStyle(
                        color: selected ? colors.white : colors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        fontFamily: 'Nunito',
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Quantidade de itens',
            child: Row(
              children: [
                _CounterButton(
                  icon: Icons.remove,
                  onTap: () {
                    if (_quantity > 1) setState(() => _quantity--);
                  },
                ),
                Expanded(
                  child: Text(
                    '$_quantity',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                      fontFamily: 'Nunito',
                    ),
                  ),
                ),
                _CounterButton(
                  icon: Icons.add,
                  onTap: () => setState(() => _quantity++),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'ONG de destino',
            child: _loadingOngs
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(
                          color: colors.greenLight),
                    ),
                  )
                : DropdownButtonHideUnderline(
                    child: DropdownButton<OngModel>(
                      value: _selectedOng,
                      isExpanded: true,
                      borderRadius: BorderRadius.circular(12),
                      dropdownColor: colors.white,
                      iconEnabledColor: colors.greenDark,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 14,
                        color: colors.textPrimary,
                      ),
                      items: _ongs
                          .map(
                            (o) => DropdownMenuItem(
                              value: o,
                              child: Text(
                                '${o.name} — ${o.category}',
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 14,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedOng = v),
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Endereço de retirada (opcional)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _cepController,
                        keyboardType: TextInputType.number,
                        maxLength: 9,
                        style: const TextStyle(
                          color: colors.textPrimary,
                          fontFamily: 'Nunito',
                        ),
                        decoration: InputDecoration(
                          hintText: 'Digite o CEP (ex: 01310-100)',
                          hintStyle: const TextStyle(
                              color: colors.textHint, fontFamily: 'Nunito'),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: colors.backgroundStart,
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                        onChanged: (_) {
                          if (_cepError.isNotEmpty) {
                            setState(() => _cepError = '');
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _searchingCep ? null : _searchCep,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colors.greenDark,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: _searchingCep
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: CircularProgressIndicator(
                                    color: colors.white, strokeWidth: 2),
                              )
                            : const Icon(Icons.search,
                                color: colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
                if (_cepError.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _cepError,
                      style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                          fontFamily: 'Nunito'),
                    ),
                  ),
                if (_resolvedAddress.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle,
                            color: colors.greenLight, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _resolvedAddress,
                            style: const TextStyle(
                              color: colors.textPrimary,
                              fontSize: 13,
                              fontFamily: 'Nunito',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedOng != null ? _confirmDonation : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.greenDark,
                foregroundColor: colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Confirmar Doação e Gerar QR Code',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Nunito',
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildQrView() {
    final donation = _createdDonation!;
    final isDelivered = donation.status == DonationStatus.delivered;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.greenLight.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Text(
                    '${donation.statusEmoji}  ${donation.statusLabel}',
                    style: const TextStyle(
                      color: colors.greenDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      fontFamily: 'Nunito',
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                QrImageView(
                  data: donation.qrData,
                  version: QrVersions.auto,
                  size: 220,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: colors.greenDark,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: colors.greenDark,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'ID: ${donation.qrData}',
                  style: const TextStyle(
                    color: colors.textSecondary,
                    fontSize: 12,
                    fontFamily: 'Nunito',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${donation.quantity}x ${donation.category} → ${donation.ongName}',
                  style: const TextStyle(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    fontFamily: 'Nunito',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _StatusTimeline(status: donation.status),
          const SizedBox(height: 20),
          if (!isDelivered)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _advanceStatus,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: colors.greenDark),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Simular Próxima Etapa →',
                  style: TextStyle(
                    color: colors.greenDark,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Nunito',
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => setState(() {
                _showQr = false;
                _createdDonation = null;
                _quantity = 1;
                _resolvedAddress = '';
                _cepController.clear();
              }),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.greenDark,
                foregroundColor: colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Fazer Nova Doação',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontFamily: 'Nunito'),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: colors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontFamily: 'Nunito',
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  const _CounterButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: colors.cardBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: colors.greenDark, size: 20),
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.status});
  final DonationStatus status;

  static const _steps = [
    (DonationStatus.received, '📦', 'Recebido'),
    (DonationStatus.sorting, '🔍', 'Em Triagem'),
    (DonationStatus.inTransit, '🚚', 'Em Transporte'),
    (DonationStatus.delivered, '❤️', 'Entregue'),
  ];

  @override
  Widget build(BuildContext context) {
    final currentIdx =
        _steps.indexWhere((s) => s.$1 == status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rastreamento',
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontFamily: 'Nunito',
            ),
          ),
          const SizedBox(height: 12),
          ..._steps.asMap().entries.map((entry) {
            final i = entry.key;
            final (_, emoji, label) = entry.value;
            final isDone = i <= currentIdx;
            final isCurrent = i == currentIdx;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isDone
                          ? colors.greenDark
                          : colors.cardBackground,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        emoji,
                        style: TextStyle(
                            fontSize: isDone ? 16 : 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: TextStyle(
                      color: isDone
                          ? colors.textPrimary
                          : colors.textHint,
                      fontWeight: isCurrent
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 14,
                      fontFamily: 'Nunito',
                    ),
                  ),
                  if (isCurrent) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: colors.greenLight.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'ATUAL',
                        style: TextStyle(
                          color: colors.greenDark,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Nunito',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

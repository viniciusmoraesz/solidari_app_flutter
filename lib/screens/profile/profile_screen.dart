import 'package:flutter/material.dart';
import '../../theme/app_colors.dart' as colors;
import '../../models/donation_model.dart';
import '../../models/impact_score_model.dart';
import '../../services/donation_service.dart';
import '../../services/impact_score_service.dart';
import '../../services/viacep_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late ImpactScoreModel _score;
  late List<DonationModel> _donations;

  final _cepController = TextEditingController();
  bool _searchingCep = false;
  String _cepError = '';
  String _resolvedAddress = '';

  final _viaCepService = ViaCepService();

  @override
  void initState() {
    super.initState();
    _score = ImpactScoreService.currentScore;
    _donations = DonationService.donations.take(5).toList();
  }

  @override
  void dispose() {
    _cepController.dispose();
    super.dispose();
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
      _resolvedAddress = '';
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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _UserCard(score: _score),
                      const SizedBox(height: 16),
                      _ImpactScoreCard(score: _score),
                      const SizedBox(height: 16),
                      _StatsRow(
                        donatedItems: _score.donatedItems,
                        deliveries: _score.completedDeliveries,
                        ongs: _score.ongsSupported,
                      ),
                      const SizedBox(height: 20),
                      _ViaCepSection(
                        controller: _cepController,
                        searching: _searchingCep,
                        error: _cepError,
                        resolvedAddress: _resolvedAddress,
                        onSearch: _searchCep,
                      ),
                      const SizedBox(height: 20),
                      _DonationHistorySection(donations: _donations),
                      const SizedBox(height: 20),
                      _NewDonationButton(
                        onTap: () =>
                            Navigator.pushNamed(context, '/donation')
                                .then((_) => setState(() {
                                      _score =
                                          ImpactScoreService.currentScore;
                                      _donations = DonationService.donations
                                          .take(5)
                                          .toList();
                                    })),
                      ),
                    ],
                  ),
                ),
              ),
              _ProfileBottomNav(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.greenLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, color: colors.white),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Solidari',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colors.greenDark,
                  fontFamily: 'Nunito',
                ),
              ),
            ],
          ),
          const Icon(Icons.notifications, color: colors.greenDark, size: 28),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.score});
  final ImpactScoreModel score;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [colors.greenDark, colors.greenAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.greenDark.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('👨🏻‍💼', style: TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bruno Silva',
                  style: TextStyle(
                    color: colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Nunito',
                  ),
                ),
                const Text(
                  'bruno@solidari.com',
                  style: TextStyle(
                    color: colors.white,
                    fontSize: 13,
                    fontFamily: 'Nunito',
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Text(
                    '${score.levelEmoji} ${score.level}',
                    style: const TextStyle(
                      color: colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Nunito',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImpactScoreCard extends StatelessWidget {
  const _ImpactScoreCard({required this.score});
  final ImpactScoreModel score;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.white,
        borderRadius: BorderRadius.circular(24),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Impact Score',
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Nunito',
                ),
              ),
              Text(
                '${score.levelEmoji} ${score.level}',
                style: const TextStyle(
                  color: colors.greenDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  fontFamily: 'Nunito',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${score.score}',
            style: const TextStyle(
              color: colors.textPrimary,
              fontSize: 48,
              fontWeight: FontWeight.w900,
              fontFamily: 'Nunito',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'pontos  •  próximo nível: ${score.nextLevelScore}',
            style: const TextStyle(
              color: colors.textHint,
              fontSize: 12,
              fontFamily: 'Nunito',
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: score.nextLevelProgress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: colors.cardBackground,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(colors.greenLight),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Fórmula: (${score.donatedItems} itens × 10) + (${score.completedDeliveries} entregas × 20) + (${score.ongsSupported} ONGs × 5)',
            style: const TextStyle(
              color: colors.textHint,
              fontSize: 11,
              fontFamily: 'Nunito',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.donatedItems,
    required this.deliveries,
    required this.ongs,
  });
  final int donatedItems;
  final int deliveries;
  final int ongs;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatItem(
              value: '$donatedItems', label: 'Itens\nDoados', emoji: '📦'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatItem(
              value: '$deliveries', label: 'Entregas\nConcluídas', emoji: '❤️'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatItem(
              value: '$ongs', label: 'ONGs\nApoiadas', emoji: '🤝'),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem(
      {required this.value, required this.label, required this.emoji});
  final String value;
  final String label;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: colors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              fontFamily: 'Nunito',
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: colors.textSecondary,
              fontSize: 10,
              fontFamily: 'Nunito',
            ),
          ),
        ],
      ),
    );
  }
}

class _ViaCepSection extends StatelessWidget {
  const _ViaCepSection({
    required this.controller,
    required this.searching,
    required this.error,
    required this.resolvedAddress,
    required this.onSearch,
  });
  final TextEditingController controller;
  final bool searching;
  final String error;
  final String resolvedAddress;
  final VoidCallback onSearch;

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
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  color: colors.greenAccent, size: 18),
              const SizedBox(width: 6),
              const Text(
                'Busca por CEP  •  ViaCEP',
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Nunito',
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.greenLight.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'API REAL',
                  style: TextStyle(
                    color: colors.greenDark,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Nunito',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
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
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: searching ? null : onSearch,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.greenDark,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: searching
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
          if (error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                error,
                style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 12,
                    fontFamily: 'Nunito'),
              ),
            ),
          if (resolvedAddress.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.greenLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: colors.greenLight, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        resolvedAddress,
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
            ),
        ],
      ),
    );
  }
}

class _DonationHistorySection extends StatelessWidget {
  const _DonationHistorySection({required this.donations});
  final List<DonationModel> donations;

  @override
  Widget build(BuildContext context) {
    if (donations.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Histórico de Doações',
          style: TextStyle(
            color: colors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'Nunito',
          ),
        ),
        const SizedBox(height: 10),
        ...donations.map((d) => _DonationHistoryItem(donation: d)),
      ],
    );
  }
}

class _DonationHistoryItem extends StatelessWidget {
  const _DonationHistoryItem({required this.donation});
  final DonationModel donation;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.cardBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(donation.statusEmoji,
                  style: const TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${donation.quantity}x ${donation.category}',
                  style: const TextStyle(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    fontFamily: 'Nunito',
                  ),
                ),
                Text(
                  donation.ongName,
                  style: const TextStyle(
                    color: colors.textSecondary,
                    fontSize: 12,
                    fontFamily: 'Nunito',
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: donation.status == DonationStatus.delivered
                  ? colors.greenLight.withValues(alpha: 0.15)
                  : colors.cardBackground,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              donation.statusLabel,
              style: TextStyle(
                color: donation.status == DonationStatus.delivered
                    ? colors.greenDark
                    : colors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                fontFamily: 'Nunito',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NewDonationButton extends StatelessWidget {
  const _NewDonationButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.volunteer_activism),
        label: const Text(
          'Fazer Nova Doação',
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              fontFamily: 'Nunito'),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.greenDark,
          foregroundColor: colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class _ProfileBottomNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        indicatorColor: colors.greenLight,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: colors.greenDark);
          }
          return const IconThemeData(color: colors.textSecondary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
                color: colors.greenDark,
                fontSize: 12,
                fontFamily: 'Nunito');
          }
          return const TextStyle(
              color: colors.textSecondary,
              fontSize: 12,
              fontFamily: 'Nunito');
        }),
      ),
      child: NavigationBar(
        backgroundColor: colors.backgroundStart,
        selectedIndex: 2,
        onDestinationSelected: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/location');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/cashback');
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.map), label: 'Localização'),
          NavigationDestination(
              icon: Icon(Icons.attach_money), label: 'Cashback'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
          NavigationDestination(
              icon: Icon(Icons.settings), label: 'Opções'),
        ],
      ),
    );
  }
}

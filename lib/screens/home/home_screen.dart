import 'package:flutter/material.dart';
import '../../services/notification_service.dart';
import '../../services/ong_service.dart';
import '../../models/ong_model.dart';

// Cores privadas — espelho exato dos private val do HomeScreen.kt
const _bgColor = Color(0xFFF4F4F8);
const _greenMain = Color(0xFF95D5B2);
const _greenLight = Color(0xFFB5EAD7);
const _peach = Color(0xFFFFDAC1);
const _darkText = Color(0xFF1C2033);
const _grayText = Color(0xFF6F7380);
const _darkGreenButton = Color(0xFF2F6D50);
const _accentGreen = Color(0xFF216C4C);
const _softCard = Color(0xFFF8F8FB);

// Espelho exato de HomeScreen.kt
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      bottomNavigationBar: const _HomeBottomBar(),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 8),
              _TopHeader(),
              SizedBox(height: 24),
              _TitleSection(),
              SizedBox(height: 22),
              _FinanceCard(),
              SizedBox(height: 16),
              _SmallDonationCards(),
              SizedBox(height: 28),
              _UrgentHeader(),
              SizedBox(height: 14),
              _EmergencyKitchenCard(),
              SizedBox(height: 18),
              _OpenBooksCard(),
              SizedBox(height: 26),
              _ImpactSection(),
              SizedBox(height: 28),
              _OngsSection(),
              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// TopHeader — Row com avatar + "Solidari" + ícone de notificação
class _TopHeader extends StatelessWidget {
  const _TopHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text('👨🏻‍💼', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(width: 8),
            const Text(
              'Solidari',
              style: TextStyle(
                color: _accentGreen,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () => NotificationService.simulate(
              NotificationType.donationReceived),
          child: const Icon(
            Icons.notifications,
            color: _accentGreen,
            size: 22,
          ),
        ),
      ],
    );
  }
}

// TitleSection — "Como gostaria de ajudar hoje?"
class _TitleSection extends StatelessWidget {
  const _TitleSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Como gostaria de\najudar hoje?',
          style: TextStyle(
            fontSize: 30,
            height: 34 / 30,
            fontWeight: FontWeight.bold,
            color: _darkText,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Cada pequeno gesto gera uma onda\nde mudança em nossa comunidade.',
          style: TextStyle(
            fontSize: 15,
            height: 22 / 15,
            color: _grayText,
          ),
        ),
      ],
    );
  }
}

// FinanceCard — card com degradê horizontal e botão "Doar Fundos"
class _FinanceCard extends StatelessWidget {
  const _FinanceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [_greenLight, _greenMain],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0x33FFFFFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.volunteer_activism_outlined,
              color: _accentGreen,
              size: 24,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Financeiro',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Apoio direto para projetos verificados',
            style: TextStyle(fontSize: 14, color: Color(0xFF46504B)),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/donation'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _darkGreenButton,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Doar Fundos',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// SmallDonationCards — Alimentos + Roupas side by side
class _SmallDonationCards extends StatelessWidget {
  const _SmallDonationCards();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _SmallCard(
            title: 'Alimentos',
            subtitle: 'Combate à fome\nlocal',
            bgColor: Color(0xFFF1EFF8),
            circleColor: _peach,
            icon: Icon(Icons.fastfood_outlined, color: _darkText, size: 18),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _SmallCard(
            title: 'Roupas',
            subtitle: 'Compartilhe calor\ne dignidade',
            bgColor: Color(0xFFF0F0FA),
            circleColor: _greenLight,
            icon: Icon(Icons.checkroom_outlined, color: _darkText, size: 18),
          ),
        ),
      ],
    );
  }
}

// SmallCard reutilizável
class _SmallCard extends StatelessWidget {
  const _SmallCard({
    required this.title,
    required this.subtitle,
    required this.bgColor,
    required this.circleColor,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final Color bgColor;
  final Color circleColor;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 132,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: circleColor,
              shape: BoxShape.circle,
            ),
            child: icon,
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              height: 15 / 12,
              color: _grayText,
            ),
          ),
        ],
      ),
    );
  }
}

// UrgentHeader — "Causas Urgentes" + "Ver Tudo ↗"
class _UrgentHeader extends StatelessWidget {
  const _UrgentHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: const [
        Text(
          'Causas Urgentes',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _darkText,
          ),
        ),
        Text(
          'Ver Tudo ↗',
          style: TextStyle(
            fontSize: 13,
            color: _accentGreen,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// EmergencyKitchenCard — imagem kitchen + badge + progresso 78%
class _EmergencyKitchenCard extends StatelessWidget {
  const _EmergencyKitchenCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _softCard,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: Image.asset(
              'assets/images/kitchen.png',
              width: double.infinity,
              height: 170,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: _peach,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: const Text(
                        'AUXÍLIO DE EMERGÊNCIA',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF845B43),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'faltam 2 dias',
                      style: TextStyle(fontSize: 12, color: _grayText),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Cozinha Comunitária Metro',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Nosso aquecedor principal quebrou.\nPrecisamos de fundos urgentes para...',
                  style: TextStyle(
                    fontSize: 14,
                    height: 18 / 14,
                    color: _grayText,
                  ),
                ),
                const SizedBox(height: 14),
                // LinearProgressIndicator(progress = { 0.78f })
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: LinearProgressIndicator(
                    value: 0.78,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFE5E5EA),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(_greenMain),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: const [
                    Text(
                      '78% da meta de \$5.000 atingida',
                      style: TextStyle(fontSize: 11, color: _grayText),
                    ),
                    Text(
                      'Ajudar Agora',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _accentGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// OpenBooksCard — imagem books + badge EDUCAÇÃO + distância
class _OpenBooksCard extends StatelessWidget {
  const _OpenBooksCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _softCard,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: Image.asset(
              'assets/images/books.png',
              width: double.infinity,
              height: 170,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: _greenLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: const Text(
                        'EDUCAÇÃO',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2A6A51),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'ONG Verificada',
                      style: TextStyle(fontSize: 12, color: _grayText),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Fundação Open Books',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Coletando livros didáticos e materiais\nescolares usados para o próximo semestr...',
                  style: TextStyle(
                    fontSize: 14,
                    height: 18 / 14,
                    color: _grayText,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7E8FA),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.location_on,
                            color: _darkText,
                            size: 15,
                          ),
                          SizedBox(width: 4),
                          Text(
                            '3,9 km de distância',
                            style: TextStyle(fontSize: 12, color: _darkText),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/donation'),
                      child: const Text(
                        'Entregar',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _accentGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ImpactSection — FlowRow → Wrap com chips de impacto
class _ImpactSection extends StatelessWidget {
  const _ImpactSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Navegar por Impacto',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _darkText,
          ),
        ),
        const SizedBox(height: 16),
        // FlowRow → Wrap
        Wrap(
          spacing: 10,
          runSpacing: 12,
          children: const [
            _ImpactChip('Comunidade', _peach),
            _ImpactChip('Meio Ambiente', Color(0xFFDDE1FF)),
            _ImpactChip('Animais', Color(0xFFDDE1FF)),
            _ImpactChip('Saúde', Color(0xFFDDE1FF)),
            _ImpactChip('Alívio de Crises', Color(0xFFDDE1FF)),
          ],
        ),
      ],
    );
  }
}

class _ImpactChip extends StatelessWidget {
  const _ImpactChip(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: _darkText),
      ),
    );
  }
}

class _HomeBottomBar extends StatelessWidget {
  const _HomeBottomBar();

  @override
  Widget build(BuildContext context) {
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        indicatorColor: _greenMain,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: _darkGreenButton);
          }
          return const IconThemeData(color: _grayText);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(color: _darkGreenButton, fontSize: 12);
          }
          return const TextStyle(color: _grayText, fontSize: 12);
        }),
      ),
      child: NavigationBar(
        backgroundColor: const Color(0xFFF5F5F6),
        selectedIndex: 2,
        onDestinationSelected: (index) {
          if (index == 0) Navigator.pushReplacementNamed(context, '/location');
          if (index == 1) Navigator.pushReplacementNamed(context, '/cashback');
          if (index == 2) Navigator.pushNamed(context, '/profile');
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.map), label: 'Localização'),
          NavigationDestination(icon: Icon(Icons.attach_money), label: 'Cashback'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Opções'),
        ],
      ),
    );
  }
}

// Seção de ONGs — faz chamada HTTP real e exibe os resultados
class _OngsSection extends StatefulWidget {
  const _OngsSection();

  @override
  State<_OngsSection> createState() => _OngsSectionState();
}

class _OngsSectionState extends State<_OngsSection> {
  List<OngModel> _ongs = [];
  bool _loading = true;
  bool _error = false;

  final _service = OngService();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final ongs = await _service.getOngs();
      if (!mounted) return;
      setState(() {
        _ongs = ongs.take(4).toList();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'ONGs Cadastradas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _darkText,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _greenMain,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'API WEB',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: _accentGreen,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(color: _accentGreen),
            ),
          )
        else if (_error)
          Center(
            child: Text(
              'Não foi possível carregar as ONGs.',
              style: TextStyle(color: _grayText, fontSize: 13),
            ),
          )
        else
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _ongs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => _OngCard(ong: _ongs[i]),
            ),
          ),
      ],
    );
  }
}

class _OngCard extends StatelessWidget {
  const _OngCard({required this.ong});
  final OngModel ong;

  static const _categoryColors = {
    'Alimentos': Color(0xFFB5EAD7),
    'Educação': Color(0xFFDDE1FF),
    'Saúde': Color(0xFFFFE4E1),
    'Meio Ambiente': Color(0xFFD4EDDA),
    'Roupas': Color(0xFFFFDAC1),
  };

  @override
  Widget build(BuildContext context) {
    final bg = _categoryColors[ong.category] ?? const Color(0xFFF0F0FA);
    return Container(
      width: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              ong.category,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: _accentGreen,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ong.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              ong.description.isNotEmpty ? ong.description : ong.city,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: _grayText),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_on, size: 11, color: _accentGreen),
              const SizedBox(width: 2),
              Text(
                ong.city,
                style: const TextStyle(fontSize: 10, color: _accentGreen),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

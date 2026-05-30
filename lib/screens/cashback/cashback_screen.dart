import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/cashback_models.dart';
import '../../theme/app_colors.dart' as colors;

// Espelho exato de CashbackScreen.kt
class CashbackScreen extends StatefulWidget {
  const CashbackScreen({
    super.key,
    this.usuario = usuarioExemplo,
    this.impactos = impactosExemplo,
    this.parceiros = parceirosExemplo,
    this.categorias = categoriasExemplo,
    this.arvoresPlantadas = 12,
    this.refeicoesServidas = 40,
  });

  final Usuario usuario;
  final List<ImpactoItem> impactos;
  final List<Parceiro> parceiros;
  final List<String> categorias;
  final int arvoresPlantadas;
  final int refeicoesServidas;

  @override
  State<CashbackScreen> createState() => _CashbackScreenState();
}

class _CashbackScreenState extends State<CashbackScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: _CashbackBottomNav(
        onLocationTap: () =>
            Navigator.pushReplacementNamed(context, '/location'),
        onHomeTap: () => Navigator.pushNamed(context, '/profile'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.backgroundStart, colors.backgroundEnd],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _TopBar(
                nomeUsuario: widget.usuario.nome,
                avatarUrl: widget.usuario.avatarUrl,
              ),
              const SizedBox(height: 16),
              _SaldoCard(saldo: widget.usuario.saldo),
              const SizedBox(height: 24),
              _ImpactoSection(
                arvoresPlantadas: widget.arvoresPlantadas,
                refeicoesServidas: widget.refeicoesServidas,
                impactos: widget.impactos,
              ),
              const SizedBox(height: 24),
              _ParceirosSection(parceiros: widget.parceiros),
              const SizedBox(height: 16),
              _CategoriasRow(categorias: widget.categorias),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// TopBar — avatar (AsyncImage ou ícone padrão) + "Solidari" + notificação
class _TopBar extends StatelessWidget {
  const _TopBar({required this.nomeUsuario, this.avatarUrl});

  final String nomeUsuario;
  final String? avatarUrl;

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
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: colors.greenLight,
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: avatarUrl != null
                  ? CachedNetworkImage(
                      imageUrl: avatarUrl!,
                      fit: BoxFit.cover,
                    )
                  : const Icon(Icons.person, color: colors.white),
            ),
            const SizedBox(width: 8),
            const Text(
              'Solidari',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colors.greenDark,
              ),
            ),
          ],
        ),
        const Icon(Icons.notifications, color: colors.greenDark, size: 28),
      ],
    );
  }
}

// SaldoCard — degradê vertical GreenLight→GreenDark, saldo, dois botões
class _SaldoCard extends StatelessWidget {
  const _SaldoCard({required this.saldo});

  final double saldo;

  @override
  Widget build(BuildContext context) {
    final formatted = saldo.toStringAsFixed(2).replaceAll('.', ',');
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.greenLight, colors.greenDark],
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SALDO DISPONÍVEL',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.5,
              color: Color(0xCCFFFFFF),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'R\$ $formatted',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: colors.white,
                ),
              ),
              const SizedBox(width: 6),
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'BRL',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xB3FFFFFF),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/donation'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: colors.greenDark,
                  shape: const StadiumBorder(),
                ),
                child: const Text(
                  'Doar Crédito',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0x99FFFFFF)),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Histórico'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ImpactoSection — título, subtítulo e cards de impacto
class _ImpactoSection extends StatelessWidget {
  const _ImpactoSection({
    required this.arvoresPlantadas,
    required this.refeicoesServidas,
    required this.impactos,
  });

  final int arvoresPlantadas;
  final int refeicoesServidas;
  final List<ImpactoItem> impactos;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Impacto da Solidariedade',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Ao usar nossos parceiros, você ajudou a plantar $arvoresPlantadas árvores'
          ' e forneceu $refeicoesServidas refeições só este mês.',
          style: const TextStyle(
            fontSize: 14,
            height: 20 / 14,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: List.generate(impactos.length, (i) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < impactos.length - 1 ? 12 : 0),
                child: _ImpactoCard(impacto: impactos[i]),
              ),
            )),
        ),
      ],
    );
  }
}

class _ImpactoCard extends StatelessWidget {
  const _ImpactoCard({required this.impacto});

  final ImpactoItem impacto;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: impacto.corFundo,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(impacto.icone, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 12),
          Text(
            impacto.titulo,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.greenDark,
              height: 20 / 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ParceirosSection — card grande (primeiro) + cards pequenos
class _ParceirosSection extends StatelessWidget {
  const _ParceirosSection({required this.parceiros});

  final List<Parceiro> parceiros;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Vantagens dos Parceiros',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: const Text(
                'Ver tudo',
                style: TextStyle(
                  fontSize: 13,
                  color: colors.greenAccent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (parceiros.isNotEmpty) ...[
          _ParceiroCardGrande(parceiro: parceiros.first),
          const SizedBox(height: 6),
          Text(
            parceiros.first.nome,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          Text(
            parceiros.first.descricao,
            style: const TextStyle(
              fontSize: 12,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (parceiros.length > 1)
          Row(
            children: [
              for (int i = 1; i < parceiros.length; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < parceiros.length - 1 ? 12 : 0),
                    child: _ParceiroCardPequeno(parceiro: parceiros[i]),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _ParceiroCardGrande extends StatelessWidget {
  const _ParceiroCardGrande({required this.parceiro});

  final Parceiro parceiro;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: double.infinity,
        height: 200,
        child: Stack(
          children: [
            CachedNetworkImage(
              imageUrl: parceiro.imagemUrl,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
            // Overlay escuro sutil
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    colors.greenDark.withValues(alpha: 0.4),
                  ],
                ),
              ),
            ),
            // Badge no topo esquerdo
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                decoration: BoxDecoration(
                  color: colors.greenAccent.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Text(
                  parceiro.badge,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParceiroCardPequeno extends StatelessWidget {
  const _ParceiroCardPequeno({required this.parceiro});

  final Parceiro parceiro;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: double.infinity,
            height: 110,
            child: Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: parceiro.imagemUrl,
                  width: double.infinity,
                  height: 110,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.greenDark.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    child: Text(
                      parceiro.badge,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          parceiro.nome,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        Text(
          parceiro.descricao,
          style: const TextStyle(
            fontSize: 11,
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

// CategoriasRow — chips com seleção, estado interno (equivalente ao remember)
class _CategoriasRow extends StatefulWidget {
  const _CategoriasRow({required this.categorias});

  final List<String> categorias;

  @override
  State<_CategoriasRow> createState() => _CategoriasRowState();
}

class _CategoriasRowState extends State<_CategoriasRow> {
  late String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.categorias.isNotEmpty ? widget.categorias.first : null;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: widget.categorias.map((categoria) {
          final selecionada = categoria == _selected;
          return GestureDetector(
            onTap: () => setState(() => _selected = categoria),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: selecionada
                    ? colors.greenLight.withValues(alpha: 0.25)
                    : Colors.white,
                borderRadius: BorderRadius.circular(50),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: Text(
                categoria,
                style: TextStyle(
                  fontSize: 13,
                  color:
                      selecionada ? colors.greenDark : colors.textSecondary,
                  fontWeight: selecionada
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// Bottom navigation da CashbackScreen — Material3 NavigationBar
class _CashbackBottomNav extends StatelessWidget {
  const _CashbackBottomNav({
    required this.onLocationTap,
    required this.onHomeTap,
  });

  final VoidCallback onLocationTap;
  final VoidCallback onHomeTap;

  @override
  Widget build(BuildContext context) {
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        indicatorColor: colors.greenLight,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: colors.greenDark);
          }
          return const IconThemeData(color: Color(0xFF7A7F95));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(color: colors.greenDark, fontSize: 12);
          }
          return const TextStyle(color: Color(0xFF7A7F95), fontSize: 12);
        }),
      ),
      child: NavigationBar(
        backgroundColor: const Color(0xFFE8ECEE),
        selectedIndex: 1,
        onDestinationSelected: (index) {
          if (index == 0) onLocationTap();
          if (index == 2) onHomeTap();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map),
            label: 'Localização',
          ),
          NavigationDestination(
            icon: Icon(Icons.attach_money),
            label: 'Cashback',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'Opções',
          ),
        ],
      ),
    );
  }
}

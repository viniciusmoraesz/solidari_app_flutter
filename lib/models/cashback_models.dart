import 'package:flutter/material.dart';

// Espelho exato dos data classes de CashbackScreen.kt
class Usuario {
  const Usuario({
    required this.nome,
    required this.saldo,
    this.avatarUrl,
  });

  final String nome;
  final double saldo;
  final String? avatarUrl;
}

class ImpactoItem {
  const ImpactoItem({
    required this.icone,
    required this.titulo,
    required this.corFundo,
  });

  final String icone;
  final String titulo;
  final Color corFundo;
}

class Parceiro {
  const Parceiro({
    required this.nome,
    required this.descricao,
    required this.badge,
    required this.imagemUrl,
    this.destaque = false,
  });

  final String nome;
  final String descricao;
  final String badge;
  final String imagemUrl;
  final bool destaque;
}

// Dados de exemplo — substituir por chamadas ao backend futuramente
const usuarioExemplo = Usuario(nome: 'Bruno', saldo: 428.50);

const impactosExemplo = [
  ImpactoItem(
    icone: '🌿',
    titulo: 'Restauração\nAmbiental',
    corFundo: Color(0xFFFDE8D8),
  ),
  ImpactoItem(
    icone: '🤝',
    titulo: 'Bem-estar\nComunitário',
    corFundo: Color(0xFFD8F0E8),
  ),
];

const parceirosExemplo = [
  Parceiro(
    nome: 'Green Leaf Cafe',
    descricao: 'Refeições sustentáveis e cafés especiais',
    badge: '15% CASHBACK',
    imagemUrl:
        'https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=800&q=80',
    destaque: true,
  ),
  Parceiro(
    nome: 'Vitality Gym',
    descricao: 'Saúde e Bem-estar',
    badge: '10% OFF',
    imagemUrl:
        'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80',
  ),
  Parceiro(
    nome: 'Eco Threads',
    descricao: 'Moda Consciente',
    badge: 'SOLIDARITY+',
    imagemUrl:
        'https://images.unsplash.com/photo-1489987707025-afc232f7ea0f?w=400&q=80',
  ),
];

const categoriasExemplo = [
  'Comunidade',
  'Meio Ambiente',
  'Educação',
  'Saúde',
  'Cultura',
];

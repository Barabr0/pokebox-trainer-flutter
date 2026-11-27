import 'package:flutter/material.dart';

const _typeColors = <String, Color>{
  'normal': Color(0xFF8A8A6D),
  'fire': Color(0xFFE25B45),
  'water': Color(0xFF3F7FD0),
  'electric': Color(0xFFB88A00),
  'grass': Color(0xFF3E9B55),
  'ice': Color(0xFF3A9EA5),
  'fighting': Color(0xFFB23A32),
  'poison': Color(0xFF8E4A9E),
  'ground': Color(0xFFA9773B),
  'flying': Color(0xFF7468C4),
  'psychic': Color(0xFFD6487A),
  'bug': Color(0xFF7E9220),
  'rock': Color(0xFF8F7A32),
  'ghost': Color(0xFF5F4B8B),
  'dragon': Color(0xFF5A3FD1),
  'dark': Color(0xFF5C4A40),
  'steel': Color(0xFF64808F),
  'fairy': Color(0xFFC2649A),
};

/// Warna mengikuti tipe pertama
Color colorFor(List<String> tipe) =>
    (tipe.isEmpty ? null : _typeColors[tipe.first]) ?? const Color(0xFF607D8B);

class TypeChips extends StatelessWidget {
  final List<String> tipe;
  final Color color;
  const TypeChips(this.tipe, {super.key, this.color = Colors.white24});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final t in tipe)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(20)),
            child: Text(title(t),
                style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
      ],
    );
  }
}

String title(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

String number(int n) => '#${n.toString().padLeft(3, '0')}';

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

class Sprite extends StatelessWidget {
  final String url;
  final double? size;
  const Sprite(this.url, {super.key, this.size});

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(Icons.image_not_supported, color: Colors.white70);
    if (url.isEmpty) return fallback;
    return Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.none,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}

class PokemonCard extends StatelessWidget {
  final int nomorUrut;
  final String name;
  final String sprite;
  final List<String> tipe;
  final String? subtitle;
  final VoidCallback onTap;

  const PokemonCard({
    super.key,
    required this.nomorUrut,
    required this.name,
    required this.sprite,
    required this.tipe,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colorFor(tipe),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(number(nomorUrut),
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
              Text(title(name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              TypeChips(tipe),
              Expanded(child: Center(child: Sprite(sprite, size: 110))),
              if (subtitle != null)
                Text(subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

const pokemonGrid = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 220,
  mainAxisExtent: 200,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
);

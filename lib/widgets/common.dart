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

Color colorFor(List<String> types) =>
    (types.isEmpty ? null : _typeColors[types.first]) ??
    const Color(0xFF607D8B);

String titleCase(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

String formatNumber(int n) => '#${n.toString().padLeft(3, '0')}';

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<bool> confirm(BuildContext context, String title, String message) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal')),
        FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Ya')),
      ],
    ),
  );
  return ok == true;
}

class NetworkPicture extends StatelessWidget {
  final String url;
  final double size;
  const NetworkPicture(this.url, {super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) =>
          Icon(Icons.image_not_supported, size: size / 2, color: Colors.grey),
    );
  }
}

class TypeChips extends StatelessWidget {
  final List<String> types;
  final Color color;
  const TypeChips(this.types, {super.key, this.color = Colors.white24});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final t in types)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(20)),
            child: Text(titleCase(t),
                style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
      ],
    );
  }
}

class ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorRetry(this.message, {super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}

/// Logo kotak, sama dengan splash
class BoxLogo extends StatelessWidget {
  final double size;
  const BoxLogo({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: size,
            height: size * 0.22,
            decoration: BoxDecoration(
              color: const Color(0xFF48BFB0),
              borderRadius: BorderRadius.circular(size * 0.07),
            ),
          ),
          SizedBox(height: size * 0.04),
          Container(
            width: size * 0.9,
            height: size * 0.58,
            decoration: BoxDecoration(
              color: const Color(0xFF2A9D8F),
              borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(size * 0.12)),
            ),
            child: Icon(Icons.bolt,
                color: const Color(0xFFFFD166), size: size * 0.44),
          ),
        ],
      ),
    );
  }
}

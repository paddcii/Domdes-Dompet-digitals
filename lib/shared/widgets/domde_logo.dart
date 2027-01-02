import 'package:flutter/material.dart' hide Text;
import 'tr_text.dart';

/// Logo teks "Domde". Bila file logo dari Figma diletakkan di `assets/images/`
/// dan namanya diisi pada [asset], gambar itu dipakai menggantikan teks.
class DomdeLogo extends StatelessWidget {
  final double size;
  final Color color;
  final bool outlined;
  final String? asset;

  const DomdeLogo({super.key, this.size = 24, this.color = Colors.white, this.outlined = false, this.asset});

  Widget _text() {
    final base = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w800,
      fontStyle: FontStyle.italic,
      letterSpacing: size * 0.04,
      height: 1,
    );
    if (outlined) {
      return Text(
        'Domde',
        style: base.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = color,
        ),
      );
    }
    return Text('Domde', style: base.copyWith(color: color));
  }

  @override
  Widget build(BuildContext context) {
    if (asset == null) return _text();
    return Image.asset(asset!, height: size * 1.3, errorBuilder: (_, __, ___) => _text());
  }
}

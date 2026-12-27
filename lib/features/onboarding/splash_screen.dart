import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/state/account_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/domde_logo.dart';

/// Splash: latar ungu dengan bentuk lingkaran warna-warni dan logo putih.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1800), _next);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _next() async {
    final account = context.read<AccountProvider>();
    var waited = 0;
    while (!account.ready && waited < 30) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      waited++;
      if (!mounted) return;
    }
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, account.loggedIn ? AppRoutes.home : AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.purple,
      body: Stack(fit: StackFit.expand, children: [
        CustomPaint(painter: _SplashPainter()),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const DomdeLogo(size: 58, color: Colors.white),
            const SizedBox(height: 6),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(color: AppTheme.cyan, borderRadius: BorderRadius.circular(2)),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _SplashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final h = s.height;
    canvas.drawRect(Offset.zero & s, Paint()..color = AppTheme.purple);
    canvas.drawCircle(Offset(w, 0), w * 0.62, Paint()..color = AppTheme.lime); // kanan atas
    canvas.drawCircle(Offset.zero, w * 0.2, Paint()..color = AppTheme.pink); // kiri atas
    canvas.drawCircle(Offset(0, h), w * 0.98, Paint()..color = AppTheme.cyan); // kiri bawah
    canvas.drawCircle(Offset(w, h), w * 0.36, Paint()..color = const Color(0xFFFF8A00)); // kanan bawah
    canvas.drawCircle(Offset(0, h), w * 0.2, Paint()..color = AppTheme.lime); // pojok kiri bawah
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

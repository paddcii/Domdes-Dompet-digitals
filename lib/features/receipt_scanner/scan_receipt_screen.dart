import 'package:camera/camera.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/state/auth_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/services/ocr_service.dart';
import '../../data/services/receipt_parser.dart';
import '../transactions/transaction_form_screen.dart';
import 'review_receipt_screen.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

/// Scan struk: pratinjau kamera langsung, garis pemindai, tombol flash & galeri,
/// dan panel hijau limau di bawah (sesuai desain "scan budget").
class ScanReceiptScreen extends StatefulWidget {
  const ScanReceiptScreen({super.key});

  @override
  State<ScanReceiptScreen> createState() => _ScanReceiptScreenState();
}

class _ScanReceiptScreenState extends State<ScanReceiptScreen> with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final _picker = ImagePicker();
  final _ocr = OcrService();
  late final AnimationController _line = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat(reverse: true);

  CameraController? _cam;
  String? _camError;
  bool _torch = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _line.dispose();
    _cam?.dispose();
    _ocr.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      final c = _cam;
      if (c != null) {
        setState(() => _cam = null);
        c.dispose();
      }
    } else if (state == AppLifecycleState.resumed && _cam == null && !_busy) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) {
        if (mounted) setState(() => _camError = 'No camera found on this device.');
        return;
      }
      final back = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cams.first);
      final c = CameraController(back, ResolutionPreset.veryHigh, enableAudio: false);
      await c.initialize();
      await c.setFlashMode(FlashMode.off);
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() {
        _cam = c;
        _camError = null;
        _torch = false;
      });
    } on CameraException catch (e) {
      if (mounted) {
        setState(() => _camError = e.code == 'CameraAccessDenied'
            ? context.tr('Camera permission was denied. Allow it in Settings, or pick a photo from your gallery.')
            : context.tr('Camera error: {error}', {'error': e.description ?? e.code}));
      }
    } catch (e) {
      if (mounted) setState(() => _camError = context.tr('Camera unavailable: {error}', {'error': e}));
    }
  }

  Future<void> _toggleTorch() async {
    final c = _cam;
    if (c == null) return;
    try {
      await c.setFlashMode(_torch ? FlashMode.off : FlashMode.torch);
      setState(() => _torch = !_torch);
    } catch (_) {}
  }

  Future<void> _capture() async {
    final c = _cam;
    if (c == null || _busy || c.value.isTakingPicture) return;
    try {
      final file = await c.takePicture();
      await _process(file.path);
    } catch (e) {
      if (mounted) _toast(context.tr('Could not take the photo: {error}', {'error': e}));
    }
  }

  Future<void> _gallery() async {
    context.read<AuthProvider>().skipNextLock = true;
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 95, maxWidth: 2800);
      if (file == null || !mounted) return;
      await _process(file.path);
    } catch (e) {
      if (mounted) _toast(context.tr('Could not open the gallery: {error}', {'error': e}));
    }
  }

  Future<void> _process(String path) async {
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      final raw = await _ocr.read(path);
      if (!mounted) return;
      if (raw.trim().isEmpty) {
        _toast('Text not readable. Try again with brighter light and a flat receipt.');
        return;
      }
      final parsed = ReceiptParser.parse(raw);
      final saved = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => ReviewReceiptScreen(imagePath: path, parsed: parsed)),
      );
      if (saved == true && mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) _toast(context.tr('Failed to process the receipt: {error}', {'error': e}));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final cam = _cam;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        if (cam != null && cam.value.isInitialized && cam.value.previewSize != null)
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: cam.value.previewSize!.height,
              height: cam.value.previewSize!.width,
              child: CameraPreview(cam),
            ),
          )
        else
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: _camError == null
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.no_photography_outlined, color: Colors.white70, size: 48),
                      const SizedBox(height: 12),
                      Text(_camError!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                    ]),
            ),
          ),
        // garis pemindai
        Positioned.fill(
          child: IgnorePointer(
            child: LayoutBuilder(builder: (context, c) {
              final top = c.maxHeight * 0.16;
              final bottom = c.maxHeight * 0.58;
              return AnimatedBuilder(
                animation: _line,
                builder: (context, _) => Stack(children: [
                  Positioned(
                    left: 20,
                    right: 20,
                    top: top + (bottom - top) * _line.value,
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3DDCD3),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [BoxShadow(color: const Color(0xFF3DDCD3).withValues(alpha: 0.7), blurRadius: 14, spreadRadius: 1)],
                      ),
                    ),
                  ),
                ]),
              );
            }),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
            ),
          ),
        ),
        // panel bawah
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, 14, 20, 16 + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(
              color: AppTheme.lime,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.ink.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 12),
              const Text('Scan your receipt', style: TextStyle(color: AppTheme.ink, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Place the receipt flat inside the frame with good light.',
                  textAlign: TextAlign.center, style: TextStyle(color: AppTheme.ink.withValues(alpha: 0.7), fontSize: 12.5)),
              const SizedBox(height: 14),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.center, children: [
                _RoundButton(icon: _torch ? Icons.flash_on : Icons.flash_off, onTap: _cam == null ? null : _toggleTorch),
                GestureDetector(
                  onTap: (_cam == null || _busy) ? null : _capture,
                  child: Container(
                    width: 68,
                    height: 68,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppTheme.ink, width: 2.5)),
                    child: Container(
                      decoration: BoxDecoration(color: _cam == null ? AppTheme.ink.withValues(alpha: 0.35) : AppTheme.ink, shape: BoxShape.circle),
                      child: _busy ? const Padding(padding: EdgeInsets.all(18), child: CircularProgressIndicator(strokeWidth: 3, color: AppTheme.lime)) : null,
                    ),
                  ),
                ),
                _RoundButton(icon: Icons.photo_library_outlined, onTap: _busy ? null : _gallery),
              ]),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => const TransactionFormScreen())),
                child: const Text('Enter manually', style: TextStyle(color: AppTheme.ink, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _RoundButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(color: AppTheme.ink.withValues(alpha: onTap == null ? 0.35 : 0.85), shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

import 'package:flutter/material.dart' hide Text;
import '../../l10n/app_l10n.dart';
import 'tr_text.dart';

/// Memuat data async dan memuat ulang bila [dep] berubah. Data lama tetap
/// ditampilkan selama pemuatan ulang sehingga layar tidak berkedip.
class AsyncData<T> extends StatefulWidget {
  final Future<T> Function() load;
  final int dep;
  final Widget Function(BuildContext context, T data) builder;

  const AsyncData({super.key, required this.load, required this.dep, required this.builder});

  @override
  State<AsyncData<T>> createState() => _AsyncDataState<T>();
}

class _AsyncDataState<T> extends State<AsyncData<T>> {
  late Future<T> _future;
  T? _last;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  @override
  void didUpdateWidget(covariant AsyncData<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dep != widget.dep) _future = widget.load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasData) _last = snap.data;
        final data = _last;
        if (data == null) {
          if (snap.hasError) return Center(child: Text(context.tr('Something went wrong: {error}', {'error': snap.error})));
          return const Center(child: CircularProgressIndicator());
        }
        return widget.builder(context, data);
      },
    );
  }
}

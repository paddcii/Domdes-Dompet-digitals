import 'package:flutter/material.dart';

/// Form dalam bottom sheet. Setiap form adalah StatefulWidget yang memiliki
/// controller-nya sendiri, sehingga aman ditutup/dibuka tanpa error
/// "TextEditingController was used after being disposed".
Future<T?> showFormSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: builder(ctx),
      ),
    ),
  );
}

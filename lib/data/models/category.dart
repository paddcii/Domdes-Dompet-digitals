import 'tx_type.dart';

class TxCategory {
  final int? id;
  final String name;
  final TxType type;
  final String icon;
  final int color;

  const TxCategory({this.id, required this.name, required this.type, required this.icon, required this.color});

  factory TxCategory.fromMap(Map<String, Object?> m) => TxCategory(
        id: m['id'] as int,
        name: m['name'] as String,
        type: txTypeFrom(m['type'] as String),
        icon: m['icon'] as String,
        color: (m['color'] as num).toInt(),
      );

  Map<String, Object?> toMap() => {'id': id, 'name': name, 'type': type.name, 'icon': icon, 'color': color};
}

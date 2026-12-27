enum Period { day, week, month }

extension PeriodX on Period {
  String get label => switch (this) {
        Period.day => 'Hari',
        Period.week => 'Minggu',
        Period.month => 'Bulan',
      };
}

/// Rentang waktu [start, end) — `end` bersifat eksklusif.
class DateRange {
  final DateTime start;
  final DateTime end;
  const DateRange(this.start, this.end);

  factory DateRange.of(Period p, [DateTime? ref]) {
    final d = ref ?? DateTime.now();
    final today = DateTime(d.year, d.month, d.day);
    switch (p) {
      case Period.day:
        return DateRange(today, today.add(const Duration(days: 1)));
      case Period.week:
        return DateRange(today.subtract(const Duration(days: 6)), today.add(const Duration(days: 1)));
      case Period.month:
        return DateRange.month(d);
    }
  }

  factory DateRange.month(DateTime d) => DateRange(DateTime(d.year, d.month), DateTime(d.year, d.month + 1));
}

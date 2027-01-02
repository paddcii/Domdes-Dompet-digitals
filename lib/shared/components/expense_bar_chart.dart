import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart' hide Text;
import '../widgets/tr_text.dart';

class ExpenseBarChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final double height;

  const ExpenseBarChart({super.key, required this.values, required this.labels, this.height = 180});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final barWidth = values.length > 20 ? 5.0 : (values.length > 8 ? 9.0 : 16.0);
    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));

    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: hidden,
            rightTitles: hidden,
            topTitles: hidden,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 26,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  final text = (i >= 0 && i < labels.length) ? labels[i] : '';
                  if (text.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(text, style: const TextStyle(fontSize: 10)),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < values.length; i++)
              BarChartGroupData(x: i, barRods: [
                BarChartRodData(toY: values[i], width: barWidth, color: color, borderRadius: BorderRadius.circular(3)),
              ]),
          ],
        ),
      ),
    );
  }
}

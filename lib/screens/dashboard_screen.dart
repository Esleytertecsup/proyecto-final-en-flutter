import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:money_track_app/models/expense.dart';
import 'package:money_track_app/providers/expense_provider.dart';

final currencyFormatter = NumberFormat.currency(locale: 'es_ES', symbol: '\$');

// Clase para envolver las estadísticas de manera segura
class ExpenseStats {
  final double totalSpent;
  final Map<String, double> categoryBreakdown;
  final Map<String, double> monthlyTrend;
  final double maxMonthlyExpense;

  ExpenseStats({
    required this.totalSpent,
    required this.categoryBreakdown,
    required this.monthlyTrend,
    required this.maxMonthlyExpense,
  });
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenses = ref.watch(expenseProvider);

    if (expenses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'Añade gastos para ver tus estadísticas.',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    final stats = _calculateStats(expenses);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTotalSummaryCard(context, stats.totalSpent),
          const SizedBox(height: 24),

          // Pasar todas las estadísticas, la lógica de cálculo está limpia
          _buildCategoryPieChart(context, stats),
          const SizedBox(height: 24),

          _buildMonthlyBarChart(context, stats),
        ],
      ),
    );
  }

  // Tarjeta de Resumen
  Widget _buildTotalSummaryCard(BuildContext context, double totalSpent) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gasto Total Acumulado',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              currencyFormatter.format(totalSpent),
              style: const TextStyle(
                fontSize: 40,
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Gráfico de Torta por Categoría
  Widget _buildCategoryPieChart(BuildContext context, ExpenseStats stats) {
    if (stats.categoryBreakdown.isEmpty || stats.totalSpent == 0) {
        return const SizedBox.shrink(); // No mostrar si no hay datos
    }

    final categoryBreakdown = stats.categoryBreakdown;
    final totalSpent = stats.totalSpent;
    
    final List<Color> colors = [
      Colors.red.shade600,
      Colors.blue.shade600,
      Colors.green.shade600,
      Colors.purple.shade600,
      Colors.yellow.shade800,
      Colors.teal.shade600,
      Colors.grey.shade600,
    ];
    
    final pieSections = categoryBreakdown.entries.toList().asMap().entries.map((entry) {
      final index = entry.key;
      final categoryName = entry.value.key;
      final amount = entry.value.value;
      final percentage = (amount / totalSpent) * 100;
      
      return PieChartSectionData(
        color: colors[index % colors.length],
        value: amount,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        badgeWidget: Text(categoryName, style: TextStyle(fontSize: 12, color: colors[index % colors.length], fontWeight: FontWeight.bold)),
        badgePositionPercentageOffset: 1.1,
      );
    }).toList();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Distribución por Categoría',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: PieChart(
                PieChartData(
                  sections: pieSections,
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                  pieTouchData: PieTouchData(touchCallback: (FlTouchEvent event, pieTouchResponse) {
                    if (pieTouchResponse != null && pieTouchResponse.touchedSection != null) {
                       final section = pieTouchResponse.touchedSection!.touchedSection;
                       if (section != null && section.title != null) {
                         final category = categoryBreakdown.entries.toList()[pieTouchResponse.touchedSection!.touchedSectionIndex].key;
                         final value = section.value;
                         ScaffoldMessenger.of(context).clearSnackBars();
                         ScaffoldMessenger.of(context).showSnackBar(
                           SnackBar(content: Text('${category}: ${currencyFormatter.format(value)}')),
                         );
                       }
                    }
                  }),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: categoryBreakdown.entries.toList().asMap().entries.map((entry) {
                final index = entry.key;
                final categoryName = entry.value.key;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(categoryName, style: const TextStyle(fontSize: 12)),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // Gráfico de Barras Mensual
  Widget _buildMonthlyBarChart(BuildContext context, ExpenseStats stats) {
    if (stats.monthlyTrend.length < 1) {
        return const SizedBox.shrink(); 
    }
    
    final monthlyTrend = stats.monthlyTrend;
    final maxMonthlyExpense = stats.maxMonthlyExpense;

    final List<BarChartGroupData> barGroups = monthlyTrend.entries.toList().asMap().entries.map((entry) {
      final index = entry.key; 
      final amount = entry.value.value;
      
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: amount,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
            width: 15,
            borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(5),
                topRight: Radius.circular(5)),
            backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: maxMonthlyExpense * 1.1,
                color: Colors.grey.shade100,
            ),
          ),
        ],
      );
    }).toList();

    final monthLabels = monthlyTrend.keys.toList();
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tendencia Mensual de Gasto',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 250,
              child: BarChart(
                BarChartData(
                  barGroups: barGroups,
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < monthLabels.length) {
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              space: 8.0,
                              child: Text(
                                monthLabels[value.toInt()], 
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)
                              ),
                            );
                          }
                          return const Text('');
                        },
                        reservedSize: 30,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 45,
                        interval: (maxMonthlyExpense * 1.1) / 3, 
                        getTitlesWidget: (value, meta) {
                          return Text(
                            currencyFormatter.format(value.round()).replaceAll('.00', '').replaceAll('\$', ''), 
                            style: const TextStyle(fontSize: 10),
                            textAlign: TextAlign.left,
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxMonthlyExpense * 1.1, 
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      tooltipBgColor: Theme.of(context).colorScheme.primary.withOpacity(0.9),
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final month = monthlyTrend.keys.toList()[groupIndex];
                        return BarTooltipItem(
                          '$month\n',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          children: [
                            TextSpan(
                              text: currencyFormatter.format(rod.toY),
                              style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontWeight: FontWeight.w900, fontSize: 16),
                            ),
                          ],
                        );
                      }
                    )
                  )
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  // --- Lógica de Procesamiento de Datos ---

  ExpenseStats _calculateStats(List<Expense> expenses) {
    if (expenses.isEmpty) {
      return ExpenseStats(totalSpent: 0.0, categoryBreakdown: {}, monthlyTrend: {}, maxMonthlyExpense: 0.0);
    }

    double totalSpent = 0;
    final Map<String, double> categoryMap = {};
    final Map<String, double> monthlyMap = {};
    final DateFormat monthYearFormatter = DateFormat('MMM yy', 'es_ES'); 
    double maxMonthlyExpense = 0.0;

    for (final expense in expenses) {
      totalSpent += expense.amount;

      categoryMap.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );

      final monthKey = monthYearFormatter.format(expense.date);
      final currentMonthTotal = monthlyMap.update(
        monthKey,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );

      if (currentMonthTotal > maxMonthlyExpense) {
        maxMonthlyExpense = currentMonthTotal;
      }
    }
    
    return ExpenseStats(
      totalSpent: totalSpent,
      categoryBreakdown: categoryMap,
      monthlyTrend: monthlyMap,
      maxMonthlyExpense: maxMonthlyExpense,
    );
  }
}
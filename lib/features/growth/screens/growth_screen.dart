import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/colors.dart';
import '../../children/providers/children_provider.dart';
import '../providers/growth_provider.dart';
import 'add_growth_entry_screen.dart';
import 'growth_history_screen.dart';
import '../models/growth_entry_model.dart';
import '../../../shared/widgets/loading_overlay.dart';

class GrowthScreen extends StatefulWidget {
  const GrowthScreen({super.key});

  @override
  State<GrowthScreen> createState() => _GrowthScreenState();
}

class _GrowthScreenState extends State<GrowthScreen> {
  String selectedChartType = 'weight'; // weight, height, bmi

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final childrenProvider = Provider.of<ChildrenProvider>(context, listen: false);
      final growthProvider = Provider.of<GrowthProvider>(context, listen: false);

      if (childrenProvider.selectedChild != null) {
        growthProvider.fetchHistory(childrenProvider.selectedChild!.id);
        growthProvider.fetchChartData(childrenProvider.selectedChild!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final childrenProvider = Provider.of<ChildrenProvider>(context);
    final growthProvider = Provider.of<GrowthProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: LoadingOverlay(
        isLoading: growthProvider.isLoading,
        child: childrenProvider.selectedChild == null
            ? _buildEmptyState()
            : RefreshIndicator(
          onRefresh: () async {
            await growthProvider.fetchHistory(childrenProvider.selectedChild!.id);
            await growthProvider.fetchChartData(childrenProvider.selectedChild!.id);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Child Info Card
                  _buildChildInfoCard(childrenProvider.selectedChild!),

                  const SizedBox(height: 20),

                  // Latest entry card
                  if (growthProvider.entries.isNotEmpty)
                    _buildLatestEntryCard(growthProvider.entries.first),

                  const SizedBox(height: 20),

                  // Quick actions
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          'Tambah Data',
                          Icons.add,
                          AppColors.primary,
                              () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AddGrowthEntryScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionButton(
                          'Riwayat',
                          Icons.history,
                          AppColors.secondary,
                              () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const GrowthHistoryScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Chart Type Selector
                  if (growthProvider.entries.isNotEmpty)
                    _buildChartTypeSelector(),

                  const SizedBox(height: 16),

                  // Growth chart
                  _buildGrowthChart(growthProvider, childrenProvider.selectedChild!.gender),

                  const SizedBox(height: 16),

                  // Chart Legend
                  if (growthProvider.entries.isNotEmpty)
                    _buildChartLegend(),

                  const SizedBox(height: 16),

                  // Nutritional Status Explanation
                  if (growthProvider.entries.isNotEmpty &&
                      growthProvider.entries.first.statusGizi != null)
                    _buildNutritionalStatusCard(growthProvider.entries.first),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.child_care,
            size: 100,
            color: AppColors.lightGray,
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada data anak',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tambahkan data anak terlebih dahulu',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildInfoCard(dynamic child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightGray.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: child.gender == 'male'
                  ? Colors.blue.withOpacity(0.1)
                  : Colors.pink.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              child.gender == 'male' ? Icons.boy : Icons.girl,
              size: 32,
              color: child.gender == 'male' ? Colors.blue : Colors.pink,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${child.gender == 'male' ? 'Laki-laki' : 'Perempuan'} • ${child.ageString}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestEntryCard(GrowthEntryModel entry) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Data Terakhir',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                '${entry.ageMonths} bulan',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatItem('Berat', '${entry.weightKg} kg', Icons.monitor_weight),
              ),
              Container(
                width: 1,
                height: 50,
                color: Colors.white.withOpacity(0.3),
              ),
              Expanded(
                child: _buildStatItem('Tinggi', '${entry.heightCm} cm', Icons.height),
              ),
            ],
          ),
          if (entry.headCircumferenceCm != null) ...[
            const SizedBox(height: 16),
            _buildStatItem('Lingkar Kepala', '${entry.headCircumferenceCm} cm', Icons.circle_outlined),
          ],
          if (entry.statusGizi != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    _getStatusIcon(entry.statusGizi!),
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.statusGizi!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    if (status.toLowerCase().contains('gizi baik') ||
        status.toLowerCase().contains('normal')) {
      return Icons.check_circle;
    } else if (status.toLowerCase().contains('kurang') ||
        status.toLowerCase().contains('pendek')) {
      return Icons.warning;
    } else if (status.toLowerCase().contains('buruk') ||
        status.toLowerCase().contains('sangat')) {
      return Icons.error;
    }
    return Icons.info;
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartTypeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _buildChartTypeButton('Berat Badan', 'weight'),
          ),
          Expanded(
            child: _buildChartTypeButton('Tinggi Badan', 'height'),
          ),
          Expanded(
            child: _buildChartTypeButton('BMI', 'bmi'),
          ),
        ],
      ),
    );
  }

  Widget _buildChartTypeButton(String label, String type) {
    final isSelected = selectedChartType == type;
    return InkWell(
      onTap: () {
        setState(() {
          selectedChartType = type;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildGrowthChart(GrowthProvider provider, String gender) {
    if (provider.entries.isEmpty) {
      return Container(
        height: 300,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.insert_chart,
                size: 64,
                color: AppColors.lightGray,
              ),
              const SizedBox(height: 16),
              const Text(
                'Belum ada data pertumbuhan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tambahkan data untuk melihat grafik',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getChartIcon(),
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _getChartTitle(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: gender == 'male'
                      ? Colors.blue.withOpacity(0.1)
                      : Colors.pink.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  gender == 'male' ? 'Laki-laki' : 'Perempuan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: gender == 'male' ? Colors.blue : Colors.pink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: LineChart(
              _buildChartData(provider.entries, provider.chartData, gender),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getChartIcon() {
    switch (selectedChartType) {
      case 'weight':
        return Icons.monitor_weight;
      case 'height':
        return Icons.height;
      case 'bmi':
        return Icons.analytics;
      default:
        return Icons.show_chart;
    }
  }

  String _getChartTitle() {
    switch (selectedChartType) {
      case 'weight':
        return 'Grafik Berat Badan (BB/U)';
      case 'height':
        return 'Grafik Tinggi Badan (TB/U)';
      case 'bmi':
        return 'Grafik BMI (IMT/U)';
      default:
        return 'Grafik Pertumbuhan';
    }
  }

  LineChartData _buildChartData(
      List<GrowthEntryModel> entries,
      Map<String, dynamic>? chartData,
      String gender,
      ) {
    // Sort entries by age
    final sortedEntries = entries.toList()
      ..sort((a, b) => a.ageMonths.compareTo(b.ageMonths));

    // Create child data spots
    final childSpots = sortedEntries.map((entry) {
      double yValue;
      switch (selectedChartType) {
        case 'weight':
          yValue = entry.weightKg;
          break;
        case 'height':
          yValue = entry.heightCm;
          break;
        case 'bmi':
          yValue = entry.weightKg / ((entry.heightCm / 100) * (entry.heightCm / 100));
          break;
        default:
          yValue = entry.weightKg;
      }
      return FlSpot(entry.ageMonths.toDouble(), yValue);
    }).toList();

    // Get WHO standard data if available
    List<LineChartBarData> lines = [];

    // WHO Standard Lines (example - you should get this from your backend)
    if (chartData != null && chartData.containsKey('who_standards')) {
      final whoData = chartData['who_standards'] as Map<String, dynamic>?;
      if (whoData != null) {
        // Add WHO median line
        if (whoData.containsKey('median')) {
          lines.add(_createWHOLine(
            whoData['median'] as List,
            Colors.green,
            'Median (0 SD)',
          ));
        }
        // Add +2SD line
        if (whoData.containsKey('plus_2sd')) {
          lines.add(_createWHOLine(
            whoData['plus_2sd'] as List,
            Colors.orange.withOpacity(0.5),
            '+2 SD',
            isDashed: true,
          ));
        }
        // Add -2SD line
        if (whoData.containsKey('minus_2sd')) {
          lines.add(_createWHOLine(
            whoData['minus_2sd'] as List,
            Colors.orange.withOpacity(0.5),
            '-2 SD',
            isDashed: true,
          ));
        }
      }
    }

    // Add child's actual data line
    lines.add(
      LineChartBarData(
        spots: childSpots,
        isCurved: true,
        color: AppColors.primary,
        barWidth: 3,
        isStrokeCapRound: true,
        dotData: FlDotData(
          show: true,
          getDotPainter: (spot, percent, barData, index) {
            return FlDotCirclePainter(
              radius: 5,
              color: AppColors.primary,
              strokeWidth: 2,
              strokeColor: Colors.white,
            );
          },
        ),
        belowBarData: BarAreaData(
          show: true,
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withOpacity(0.2),
              AppColors.primary.withOpacity(0.05),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
    );

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        horizontalInterval: _getGridInterval(),
        verticalInterval: 6,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: AppColors.lightGray.withOpacity(0.2),
            strokeWidth: 1,
          );
        },
        getDrawingVerticalLine: (value) {
          return FlLine(
            color: AppColors.lightGray.withOpacity(0.2),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          axisNameWidget: const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Usia (bulan)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 35,
            interval: 6,
            getTitlesWidget: (value, meta) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  value.toInt().toString(),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          axisNameWidget: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _getYAxisLabel(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 45,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toStringAsFixed(selectedChartType == 'bmi' ? 1 : 0),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border(
          left: BorderSide(color: AppColors.lightGray.withOpacity(0.3), width: 1),
          bottom: BorderSide(color: AppColors.lightGray.withOpacity(0.3), width: 1),
        ),
      ),
      lineBarsData: lines,
      minX: 0,
      maxX: (sortedEntries.last.ageMonths + 6).toDouble(),
      minY: _getMinY(childSpots),
      maxY: _getMaxY(childSpots),
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          tooltipBgColor: AppColors.textPrimary,
          tooltipRoundedRadius: 8,
          tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              if (spot.barIndex == lines.length - 1) {
                // This is the child's data
                final entry = sortedEntries.firstWhere(
                      (e) => e.ageMonths.toDouble() == spot.x,
                  orElse: () => sortedEntries.first,
                );
                String valueText;
                switch (selectedChartType) {
                  case 'weight':
                    valueText = '${spot.y.toStringAsFixed(2)} kg';
                    break;
                  case 'height':
                    valueText = '${spot.y.toStringAsFixed(1)} cm';
                    break;
                  case 'bmi':
                    valueText = 'BMI: ${spot.y.toStringAsFixed(2)}';
                    break;
                  default:
                    valueText = spot.y.toStringAsFixed(2);
                }
                return LineTooltipItem(
                  '${entry.ageMonths} bulan\n$valueText',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }
              return null;
            }).toList();
          },
        ),
      ),
    );
  }

  LineChartBarData _createWHOLine(
      List<dynamic> data,
      Color color,
      String label, {
        bool isDashed = false,
      }) {
    final spots = (data as List).map((point) {
      return FlSpot(
        (point['age'] as num).toDouble(),
        (point['value'] as num).toDouble(),
      );
    }).toList();

    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: 2,
      isStrokeCapRound: true,
      dotData: FlDotData(show: false),
      dashArray: isDashed ? [5, 5] : null,
    );
  }

  double _getGridInterval() {
    switch (selectedChartType) {
      case 'weight':
        return 2.0;
      case 'height':
        return 10.0;
      case 'bmi':
        return 2.0;
      default:
        return 2.0;
    }
  }

  String _getYAxisLabel() {
    switch (selectedChartType) {
      case 'weight':
        return 'Berat (kg)';
      case 'height':
        return 'Tinggi (cm)';
      case 'bmi':
        return 'BMI';
      default:
        return '';
    }
  }

  double _getMinY(List<FlSpot> spots) {
    if (spots.isEmpty) return 0;
    final minValue = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    return (minValue - 2).floorToDouble();
  }

  double _getMaxY(List<FlSpot> spots) {
    if (spots.isEmpty) return 20;
    final maxValue = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    return (maxValue + 2).ceilToDouble();
  }

  Widget _buildChartLegend() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGray.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Keterangan:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildLegendItem(AppColors.primary, 'Data Anak', Icons.show_chart),
          const SizedBox(height: 8),
          _buildLegendItem(Colors.green, 'Standar WHO (Median)', Icons.horizontal_rule),
          const SizedBox(height: 8),
          _buildLegendItem(
            Colors.orange.withOpacity(0.7),
            'Batas Normal (±2 SD)',
            Icons.more_horiz,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 20,
                  color: Colors.blue.shade700,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Grafik menunjukkan pertumbuhan anak dibandingkan dengan standar WHO',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label, IconData icon) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildNutritionalStatusCard(GrowthEntryModel entry) {
    final statusInfo = _getStatusInfo(entry.statusGizi ?? '');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: statusInfo['color'].withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: statusInfo['color'].withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusInfo['color'],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  statusInfo['icon'],
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status Gizi',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.statusGizi ?? 'Tidak tersedia',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: statusInfo['color'],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            statusInfo['description'],
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          if (entry.recommendations != null && entry.recommendations!.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Rekomendasi:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...entry.recommendations!.map((rec) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: statusInfo['color'],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      rec,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }

  Map<String, dynamic> _getStatusInfo(String status) {
    final statusLower = status.toLowerCase();

    if (statusLower.contains('gizi baik') || statusLower.contains('normal')) {
      return {
        'color': Colors.green,
        'icon': Icons.check_circle,
        'description': 'Status gizi anak Anda berada dalam kategori normal. Pertahankan pola makan sehat dan aktivitas fisik yang cukup.',
      };
    } else if (statusLower.contains('gizi kurang') || statusLower.contains('kurus')) {
      return {
        'color': Colors.orange,
        'icon': Icons.warning_amber,
        'description': 'Anak membutuhkan peningkatan asupan nutrisi. Konsultasikan dengan dokter atau ahli gizi untuk program penambahan berat badan yang tepat.',
      };
    } else if (statusLower.contains('gizi buruk') || statusLower.contains('sangat kurus')) {
      return {
        'color': Colors.red,
        'icon': Icons.error,
        'description': 'Segera konsultasikan dengan dokter. Anak memerlukan penanganan medis dan program gizi khusus.',
      };
    } else if (statusLower.contains('gizi lebih') || statusLower.contains('gemuk')) {
      return {
        'color': Colors.orange,
        'icon': Icons.warning_amber,
        'description': 'Anak memiliki berat badan berlebih. Atur pola makan sehat dan tingkatkan aktivitas fisik. Konsultasikan dengan ahli gizi.',
      };
    } else if (statusLower.contains('obesitas')) {
      return {
        'color': Colors.red,
        'icon': Icons.error,
        'description': 'Anak mengalami obesitas. Sangat penting untuk berkonsultasi dengan dokter untuk program penurunan berat badan yang aman dan terencana.',
      };
    }

    return {
      'color': Colors.blue,
      'icon': Icons.info,
      'description': 'Status gizi anak sedang dievaluasi. Lanjutkan pemantauan rutin dan konsultasikan dengan tenaga kesehatan.',
    };
  }
}
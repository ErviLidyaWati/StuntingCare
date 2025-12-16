import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../models/growth_entry_model.dart';
import '../../../core/utils/date_utils.dart' as app_date_utils;

class GrowthDetailScreen extends StatelessWidget {
  final GrowthEntryModel entry;

  const GrowthDetailScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Pertumbuhan'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tanggal Pengukuran',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    app_date_utils.DateUtils.formatDate(entry.measurementDate),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Usia: ${entry.ageMonths} bulan',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Measurements
                  _buildSectionTitle('Pengukuran'),
                  _buildMeasurementCard(),
                  const SizedBox(height: 20),

                  // Z-Scores
                  _buildSectionTitle('Z-Score'),
                  _buildZScoreCard(),
                  const SizedBox(height: 20),

                  // Status
                  if (entry.statusGizi != null) ...[
                    _buildSectionTitle('Status Gizi'),
                    _buildStatusCard(),
                    const SizedBox(height: 20),
                  ],

                  // Recommendations
                  if (entry.recommendations != null && entry.recommendations!.isNotEmpty) ...[
                    _buildSectionTitle('Rekomendasi'),
                    _buildRecommendationsCard(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildMeasurementCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildMeasurementRow('Berat Badan', '${entry.weightKg} kg'),
          const Divider(height: 24),
          _buildMeasurementRow('Tinggi Badan', '${entry.heightCm} cm'),
          if (entry.headCircumferenceCm != null) ...[
            const Divider(height: 24),
            _buildMeasurementRow('Lingkar Kepala', '${entry.headCircumferenceCm} cm'),
          ],
        ],
      ),
    );
  }

  Widget _buildMeasurementRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildZScoreCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          if (entry.zScoreWfa != null)
            _buildZScoreRow('BB/U (Weight-for-Age)', entry.zScoreWfa!),
          if (entry.zScoreLhfa != null) ...[
            const Divider(height: 24),
            _buildZScoreRow('TB/U (Height-for-Age)', entry.zScoreLhfa!),
          ],
          if (entry.zScoreWfl != null) ...[
            const Divider(height: 24),
            _buildZScoreRow('BB/TB (Weight-for-Height)', entry.zScoreWfl!),
          ],
          if (entry.zScoreBmi != null) ...[
            const Divider(height: 24),
            _buildZScoreRow('IMT/U (BMI-for-Age)', entry.zScoreBmi!),
          ],
        ],
      ),
    );
  }

  Widget _buildZScoreRow(String label, double value) {
    Color color = AppColors.success;
    if (value < -2) {
      color = AppColors.error;
    } else if (value < -1) {
      color = AppColors.warning;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value.toStringAsFixed(2),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard() {
    Color statusColor = AppColors.success;
    if (entry.statusGizi!.contains('Tinggi') || entry.statusGizi!.contains('Buruk')) {
      statusColor = AppColors.error;
    } else if (entry.statusGizi!.contains('Sedang') || entry.statusGizi!.contains('Kurang')) {
      statusColor = AppColors.warning;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Text(
        entry.statusGizi!,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: statusColor,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildRecommendationsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: entry.recommendations!
            .map((rec) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 6, right: 12),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Text(
                  rec,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ))
            .toList(),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../models/child_model.dart';
import '../../../core/utils/date_utils.dart' as app_date_utils;

class ChildDetailScreen extends StatelessWidget {
  final ChildModel child;

  const ChildDetailScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Anak'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Navigate to edit screen
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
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
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child: Icon(
                      child.gender == 'male' ? Icons.boy : Icons.girl,
                      size: 60,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    child.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    child.ageString,
                    style: const TextStyle(
                      fontSize: 16,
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
                  _buildInfoCard(
                    'Informasi Dasar',
                    [
                      _buildInfoRow('Jenis Kelamin', child.gender == 'male' ? 'Laki-laki' : 'Perempuan'),
                      _buildInfoRow('Tanggal Lahir', app_date_utils.DateUtils.formatDate(child.dateOfBirth)),
                      _buildInfoRow('Usia', child.ageString),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    'Data Kelahiran',
                    [
                      _buildInfoRow('Berat Lahir', child.birthWeight != null ? '${child.birthWeight} kg' : '-'),
                      _buildInfoRow('Panjang Lahir', child.birthLength != null ? '${child.birthLength} cm' : '-'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoCard(
                    'Riwayat Pertumbuhan',
                    [
                      _buildInfoRow('Total Pengukuran', '0'), // TODO: Get from API
                      _buildInfoRow('Pengukuran Terakhir', '-'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
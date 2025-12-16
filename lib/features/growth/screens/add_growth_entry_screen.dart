import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../children/providers/children_provider.dart';
import '../providers/growth_provider.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/date_utils.dart' as app_date_utils;

class AddGrowthEntryScreen extends StatefulWidget {
  const AddGrowthEntryScreen({super.key});

  @override
  State<AddGrowthEntryScreen> createState() => _AddGrowthEntryScreenState();
}

class _AddGrowthEntryScreenState extends State<AddGrowthEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _headCircumferenceController = TextEditingController();

  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final childrenProvider = Provider.of<ChildrenProvider>(context);
    final growthProvider = Provider.of<GrowthProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tambah Data Pertumbuhan'),
        elevation: 0,
      ),
      body: LoadingOverlay(
        isLoading: growthProvider.isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Child info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.primary,
                        child: Icon(
                          childrenProvider.selectedChild!.gender == 'male'
                              ? Icons.boy
                              : Icons.girl,
                          size: 35,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              childrenProvider.selectedChild!.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              childrenProvider.selectedChild!.ageString,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Date selection
                const Text(
                  'Tanggal Pengukuran*',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.lightGray),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          app_date_utils.DateUtils.formatDate(_selectedDate),
                          style: const TextStyle(color: AppColors.textPrimary),
                        ),
                        const Icon(Icons.calendar_today, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _weightController,
                  label: 'Berat Badan (kg)*',
                  hint: 'Contoh: 9.5',
                  keyboardType: TextInputType.number,
                  validator: (value) => Validators.validatePositiveNumber(value, 'Berat badan'),
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _heightController,
                  label: 'Tinggi Badan (cm)*',
                  hint: 'Contoh: 72.3',
                  keyboardType: TextInputType.number,
                  validator: (value) => Validators.validatePositiveNumber(value, 'Tinggi badan'),
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _headCircumferenceController,
                  label: 'Lingkar Kepala (cm)',
                  hint: 'Contoh: 45.2',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: () => _handleSubmit(childrenProvider, growthProvider),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _handleSubmit(
      ChildrenProvider childrenProvider,
      GrowthProvider growthProvider,
      ) async {
    if (_formKey.currentState!.validate()) {
      final entryData = {
        'child_id': childrenProvider.selectedChild!.id,
        'measurement_date': app_date_utils.DateUtils.toIso8601Date(_selectedDate),
        'weight_kg': double.parse(_weightController.text),
        'height_cm': double.parse(_heightController.text),
      };

      if (_headCircumferenceController.text.isNotEmpty) {
        entryData['head_circumference_cm'] = double.parse(_headCircumferenceController.text);
      }

      final success = await growthProvider.addEntry(entryData);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data pertumbuhan berhasil ditambahkan')),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(growthProvider.error ?? 'Gagal menambahkan data')),
        );
      }
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _headCircumferenceController.dispose();
    super.dispose();
  }
}
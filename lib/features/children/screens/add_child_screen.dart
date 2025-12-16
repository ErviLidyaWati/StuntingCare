import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../providers/children_provider.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/date_utils.dart' as app_date_utils;

class AddChildScreen extends StatefulWidget {
  const AddChildScreen({super.key});

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _birthWeightController = TextEditingController();
  final _birthLengthController = TextEditingController();

  String _selectedGender = 'male';
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    final childrenProvider = Provider.of<ChildrenProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tambah Data Anak',
          style: TextStyle(
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),),
        backgroundColor: AppColors.primaryLight,
        elevation: 0,
      ),
      body: LoadingOverlay(
        isLoading: childrenProvider.isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Avatar placeholder
                Center(
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _selectedGender == 'male' ? Icons.boy : Icons.girl,
                      size: 60,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                CustomTextField(
                  controller: _nameController,
                  label: 'Nama Anak*',
                  hint: 'Masukkan nama anak',
                  validator: Validators.validateName,
                ),
                const SizedBox(height: 16),

                // Gender selection
                const Text(
                  'Jenis Kelamin*',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildGenderOption('Laki-laki', 'male', Icons.boy),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildGenderOption('Perempuan', 'female', Icons.girl),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Date of birth
                const Text(
                  'Tanggal Lahir*',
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
                          _selectedDate != null
                              ? app_date_utils.DateUtils.formatDate(_selectedDate!)
                              : 'Pilih tanggal lahir',
                          style: TextStyle(
                            color: _selectedDate != null
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                        const Icon(Icons.calendar_today, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'Data Kelahiran (Opsional)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _birthWeightController,
                  label: 'Berat Lahir (kg)',
                  hint: 'Contoh: 3.2',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _birthLengthController,
                  label: 'Panjang Lahir (cm)',
                  hint: 'Contoh: 48.5',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: () => _handleSubmit(childrenProvider),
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

  Widget _buildGenderOption(String label, String value, IconData icon) {
    final isSelected = _selectedGender == value;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedGender = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.lightGray,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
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

// Around line 240-255
  Future<void> _handleSubmit(ChildrenProvider provider) async {
    if (_formKey.currentState!.validate() && _selectedDate != null) {
      final childData = <String, dynamic>{
        'name': _nameController.text,
        'gender': _selectedGender,
        'date_of_birth': app_date_utils.DateUtils.toIso8601Date(_selectedDate!),
      };

      if (_birthWeightController.text.isNotEmpty) {
        childData['birth_weight'] = double.parse(_birthWeightController.text);
      }

      if (_birthLengthController.text.isNotEmpty) {
        childData['birth_length'] = double.parse(_birthLengthController.text);
      }

      final success = await provider.addChild(childData);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data anak berhasil ditambahkan')),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.error ?? 'Gagal menambahkan data')),
        );
      }
    } else if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal lahir harus diisi')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthWeightController.dispose();
    _birthLengthController.dispose();
    super.dispose();
  }
}
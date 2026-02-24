import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/custom_text_field.dart';

class CreateJobScreen extends StatefulWidget {
  const CreateJobScreen({super.key});

  @override
  State<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends State<CreateJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _salaryMinController = TextEditingController();
  final _salaryMaxController = TextEditingController();
  final _requirementController = TextEditingController();
  final _skillController = TextEditingController();
  final _benefitController = TextEditingController();

  String _jobType = 'Full-time';
  String _experienceLevel = 'Entry';
  final List<String> _requirements = [];
  final List<String> _skills = [];
  final List<String> _benefits = [];
  bool _isLoading = false;

  final _jobTypes = ['Full-time', 'Part-time', 'Internship', 'Contract', 'Freelance'];
  final _expLevels = ['Entry', 'Mid', 'Senior', 'Lead', 'Executive'];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _salaryMinController.dispose();
    _salaryMaxController.dispose();
    _requirementController.dispose();
    _skillController.dispose();
    _benefitController.dispose();
    super.dispose();
  }

  void _addToList(TextEditingController controller, List<String> list) {
    final text = controller.text.trim();
    if (text.isNotEmpty && !list.contains(text)) {
      setState(() {
        list.add(text);
        controller.clear();
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Job posted successfully!'),
              backgroundColor: AppColors.softGreen,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
          Navigator.pop(context);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Job Posting')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel('Basic Information'),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Job Title',
                hint: 'e.g. Software Engineer',
                controller: _titleController,
                prefixIcon: Icons.work_outline,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Description',
                hint: 'Describe the role...',
                controller: _descriptionController,
                prefixIcon: Icons.description_outlined,
                maxLines: 5,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Location',
                hint: 'e.g. Bangalore, Remote',
                controller: _locationController,
                prefixIcon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 14),
              // Job type dropdown
              _buildDropdown('Job Type', _jobType, _jobTypes, (v) {
                setState(() => _jobType = v!);
              }),
              const SizedBox(height: 14),
              _buildDropdown('Experience Level', _experienceLevel, _expLevels, (v) {
                setState(() => _experienceLevel = v!);
              }),
              const SizedBox(height: 24),
              _sectionLabel('Salary Range (₹)'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Min',
                      controller: _salaryMinController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.currency_rupee,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: CustomTextField(
                      label: 'Max',
                      controller: _salaryMaxController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.currency_rupee,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildListSection('Requirements', _requirementController, _requirements),
              const SizedBox(height: 24),
              _buildListSection('Required Skills', _skillController, _skills),
              const SizedBox(height: 24),
              _buildListSection('Benefits', _benefitController, _benefits),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Post Job',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      );

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    void Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.category_outlined),
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildListSection(String title, TextEditingController controller, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(title),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: CustomTextField(hint: 'Add $title', controller: controller)),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => _addToList(controller, items),
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.add, color: AppColors.darkGray, size: 20),
              ),
            ),
          ],
        ),
        if (items.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: items
                .map((item) => Chip(
                      label: Text(item),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => setState(() => items.remove(item)),
                    ))
                .toList(),
          ),
        ],
      ],
    );
  }
}

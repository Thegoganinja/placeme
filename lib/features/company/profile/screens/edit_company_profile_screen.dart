import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/custom_text_field.dart';

class EditCompanyProfileScreen extends StatefulWidget {
  const EditCompanyProfileScreen({super.key});

  @override
  State<EditCompanyProfileScreen> createState() => _EditCompanyProfileScreenState();
}

class _EditCompanyProfileScreenState extends State<EditCompanyProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'TechCorp Inc.');
  final _industryController = TextEditingController(text: 'Technology');
  final _descriptionController = TextEditingController();
  final _websiteController = TextEditingController();
  final _locationController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _cultureController = TextEditingController();
  final _benefitController = TextEditingController();

  String _companySize = '100-500';
  final _sizes = ['1-10', '11-50', '51-100', '100-500', '500-1000', '1000+'];
  final List<String> _benefits = ['Health Insurance', 'Remote Work', 'Stock Options'];
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _industryController.dispose();
    _descriptionController.dispose();
    _websiteController.dispose();
    _locationController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _linkedinController.dispose();
    _cultureController.dispose();
    _benefitController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Company profile updated!'),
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
      appBar: AppBar(title: const Text('Edit Company Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.softGreen, AppColors.lightGray],
                    ),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Icon(Icons.business, size: 42, color: Colors.white),
                ),
              ),
              const SizedBox(height: 28),
              _label('Company Information'),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Company Name',
                controller: _nameController,
                prefixIcon: Icons.business,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Industry',
                controller: _industryController,
                prefixIcon: Icons.category,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _companySize,
                decoration: const InputDecoration(
                  labelText: 'Company Size',
                  prefixIcon: Icon(Icons.people_outline),
                ),
                items: _sizes.map((s) => DropdownMenuItem(value: s, child: Text('$s employees'))).toList(),
                onChanged: (v) => setState(() => _companySize = v!),
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'About Company',
                controller: _descriptionController,
                maxLines: 4,
                prefixIcon: Icons.description_outlined,
              ),
              const SizedBox(height: 24),
              _label('Contact'),
              const SizedBox(height: 12),
              CustomTextField(label: 'Website', controller: _websiteController, prefixIcon: Icons.web, keyboardType: TextInputType.url),
              const SizedBox(height: 14),
              CustomTextField(label: 'Location', controller: _locationController, prefixIcon: Icons.location_on_outlined),
              const SizedBox(height: 14),
              CustomTextField(label: 'Email', controller: _emailController, prefixIcon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 14),
              CustomTextField(label: 'Phone', controller: _phoneController, prefixIcon: Icons.phone_outlined, keyboardType: TextInputType.phone),
              const SizedBox(height: 14),
              CustomTextField(label: 'LinkedIn', controller: _linkedinController, prefixIcon: Icons.link, keyboardType: TextInputType.url),
              const SizedBox(height: 24),
              _label('Culture & Benefits'),
              const SizedBox(height: 12),
              CustomTextField(label: 'Company Culture', controller: _cultureController, maxLines: 3, prefixIcon: Icons.groups_outlined),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: CustomTextField(hint: 'Add benefit', controller: _benefitController)),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      final b = _benefitController.text.trim();
                      if (b.isNotEmpty) setState(() { _benefits.add(b); _benefitController.clear(); });
                    },
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppColors.softGreen, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.add, color: AppColors.darkGray, size: 20),
                    ),
                  ),
                ],
              ),
              if (_benefits.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _benefits.map((b) => Chip(
                    label: Text(b),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => setState(() => _benefits.remove(b)),
                  )).toList(),
                ),
              ],
              const SizedBox(height: 32),
              CustomButton(text: 'Save Company Profile', isLoading: _isLoading, onPressed: _save),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String t) => Text(t, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary));
}

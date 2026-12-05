import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/repositories/profile_repository.dart';
import '../widgets/profile_setting_widgets.dart';

class EditPersonalInformationPage
    extends StatefulWidget {
  const EditPersonalInformationPage({
    super.key,
  });

  @override
  State<EditPersonalInformationPage>
  createState() =>
      _EditPersonalInformationPageState();
}

class _EditPersonalInformationPageState
    extends State<EditPersonalInformationPage> {
  final _formKey =
  GlobalKey<FormState>();

  final ProfileRepository _repository =
  const ProfileRepository();

  late final TextEditingController
  _nameController;

  late final TextEditingController
  _employeeIdController;

  late final TextEditingController
  _positionController;

  late final TextEditingController
  _departmentController;

  late final TextEditingController
  _companyController;

  late final TextEditingController
  _workTypeController;

  late final TextEditingController
  _emailController;

  late final TextEditingController
  _phoneController;

  late final TextEditingController
  _locationController;

  bool _isInitialized = false;
  bool _isSaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_isInitialized) return;

    final args =
        ModalRoute.of(context)
            ?.settings
            .arguments;

    final data =
    args is Map<String, String>
        ? args
        : <String, String>{};

    _nameController =
        TextEditingController(
          text: data['name'] ?? '',
        );

    _employeeIdController =
        TextEditingController(
          text: data['employeeId'] ?? '',
        );

    _positionController =
        TextEditingController(
          text: data['position'] ?? '',
        );

    _departmentController =
        TextEditingController(
          text: data['department'] ?? '',
        );

    _companyController =
        TextEditingController(
          text: data['company'] ?? '',
        );

    _workTypeController =
        TextEditingController(
          text: data['workType'] ?? '',
        );

    _emailController =
        TextEditingController(
          text: data['email'] ?? '',
        );

    _phoneController =
        TextEditingController(
          text: data['phone'] ?? '',
        );

    _locationController =
        TextEditingController(
          text: data['location'] ?? '',
        );

    _isInitialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _employeeIdController.dispose();
    _positionController.dispose();
    _departmentController.dispose();
    _companyController.dispose();
    _workTypeController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSettingsScaffold(
      title: 'Edit Information',
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              ProfileSectionCard(
                children: [
                  _ProfileInputField(
                    controller:
                    _nameController,
                    label: 'Full Name',
                    icon:
                    Icons
                        .person_outline_rounded,
                    validator:
                    _requiredValidator,
                  ),

                  const SizedBox(height: 14),

                  _ProfileInputField(
                    controller:
                    _employeeIdController,
                    label: 'Employee ID',
                    icon:
                    Icons.badge_outlined,
                    enabled: false,
                  ),

                  const SizedBox(height: 14),

                  _ProfileInputField(
                    controller:
                    _positionController,
                    label: 'Position',
                    icon:
                    Icons
                        .business_center_outlined,
                    enabled: false,
                  ),

                  const SizedBox(height: 14),

                  _ProfileInputField(
                    controller:
                    _departmentController,
                    label: 'Department',
                    icon:
                    Icons.groups_outlined,
                    enabled: false,
                  ),

                  const SizedBox(height: 14),

                  _ProfileInputField(
                    controller:
                    _companyController,
                    label: 'Company',
                    icon:
                    Icons
                        .apartment_outlined,
                    enabled: false,
                  ),

                  const SizedBox(height: 14),

                  _ProfileInputField(
                    controller:
                    _workTypeController,
                    label: 'Work Type',
                    icon:
                    Icons
                        .work_outline_rounded,
                    enabled: false,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              ProfileSectionCard(
                children: [
                  _ProfileInputField(
                    controller:
                    _emailController,
                    label: 'Email',
                    icon:
                    Icons.email_outlined,
                    keyboardType:
                    TextInputType
                        .emailAddress,
                    validator:
                    _emailValidator,
                  ),

                  const SizedBox(height: 14),

                  _ProfileInputField(
                    controller:
                    _phoneController,
                    label: 'Phone (Optional)',
                    icon:
                    Icons.phone_outlined,
                    keyboardType:
                    TextInputType.phone,
                  ),

                  const SizedBox(height: 14),

                  _ProfileInputField(
                    controller:
                    _locationController,
                    label: 'Location',
                    icon:
                    Icons
                        .location_on_outlined,
                    enabled: false,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              ProfilePrimaryButton(
                label: _isSaving
                    ? 'Saving...'
                    : 'Save Changes',
                icon:
                Icons.save_outlined,
                onTap: _isSaving
                    ? () {}
                    : _saveChanges,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String? _requiredValidator(
      String? value,
      ) {
    if (
    value == null ||
        value.trim().isEmpty
    ) {
      return 'This field is required';
    }

    return null;
  }

  String? _emailValidator(
      String? value,
      ) {
    if (
    value == null ||
        value.trim().isEmpty
    ) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Email is not valid';
    }

    return null;
  }

  Future<void> _saveChanges() async {
    if (
    !_formKey.currentState!
        .validate()
    ) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final updatedProfile =
      await _repository
          .updateProfile(
        name:
        _nameController
            .text
            .trim(),
        email:
        _emailController
            .text
            .trim(),
        phone:
        _phoneController
            .text
            .trim(),
      );

      if (!mounted) return;

      Navigator.of(context).pop(
        <String, String>{
          'name':
          updatedProfile.name,
          'employeeId':
          updatedProfile
              .employeeId,
          'position':
          updatedProfile.position,
          'department':
          updatedProfile
              .department,
          'company':
          updatedProfile.company,
          'workType':
          _formatWorkType(
            updatedProfile.workType,
          ),
          'email':
          updatedProfile.email,
          'phone':
          updatedProfile.phone,
          'location':
          updatedProfile.location,
        },
      );
    } catch (error) {
      if (!mounted) return;

      final message =
      error
          .toString()
          .replaceFirst(
        'Exception: ',
        '',
      );

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior:
          SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _formatWorkType(
      String value,
      ) {
    switch (value) {
      case 'full_time':
        return 'Full Time';

      case 'part_time':
        return 'Part Time';

      case 'contract':
        return 'Contract';

      case 'intern':
      case 'internship':
        return 'Internship';

      default:
        return value;
    }
  }
}

class _ProfileInputField
    extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;
  final String? Function(String?)?
  validator;
  final bool enabled;

  const _ProfileInputField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType =
        TextInputType.text,
    this.validator,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: AppColors.textDark,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: enabled
              ? AppColors.primary
              : AppColors.textSoft,
          size: 20,
        ),
        filled: true,
        fillColor:
        AppColors.background,
        contentPadding:
        const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(
            8,
          ),
          borderSide:
          BorderSide.none,
        ),
        enabledBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(
            8,
          ),
          borderSide:
          BorderSide.none,
        ),
        disabledBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(
            8,
          ),
          borderSide:
          BorderSide.none,
        ),
        focusedBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(
            8,
          ),
          borderSide:
          const BorderSide(
            color:
            AppColors.primary,
            width: 1.4,
          ),
        ),
        errorBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(
            8,
          ),
          borderSide:
          const BorderSide(
            color:
            AppColors.danger,
            width: 1.2,
          ),
        ),
        focusedErrorBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(
            8,
          ),
          borderSide:
          const BorderSide(
            color:
            AppColors.danger,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}
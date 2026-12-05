import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/repositories/profile_repository.dart';
import '../widgets/profile_setting_widgets.dart';

class EditPersonalInformationPage extends StatefulWidget {
  const EditPersonalInformationPage({
    super.key,
  });

  @override
  State<EditPersonalInformationPage> createState() =>
      _EditPersonalInformationPageState();
}

class _EditPersonalInformationPageState
    extends State<EditPersonalInformationPage> {
  static const int _maxAvatarBytes = 5 * 1024 * 1024;

  final _formKey = GlobalKey<FormState>();
  final ProfileRepository _repository = const ProfileRepository();
  final ImagePicker _imagePicker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _employeeIdController;
  late final TextEditingController _positionController;
  late final TextEditingController _departmentController;
  late final TextEditingController _companyController;
  late final TextEditingController _workTypeController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _locationController;

  String? _avatarUrl;
  bool _isInitialized = false;
  bool _isSaving = false;
  bool _isUploadingAvatar = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_isInitialized) return;

    final args = ModalRoute.of(context)?.settings.arguments;
    final data = args is Map<String, String> ? args : <String, String>{};

    _nameController = TextEditingController(text: data['name'] ?? '');
    _employeeIdController =
        TextEditingController(text: data['employeeId'] ?? '');
    _positionController = TextEditingController(text: data['position'] ?? '');
    _departmentController =
        TextEditingController(text: data['department'] ?? '');
    _companyController = TextEditingController(text: data['company'] ?? '');
    _workTypeController = TextEditingController(text: data['workType'] ?? '');
    _emailController = TextEditingController(text: data['email'] ?? '');
    _phoneController = TextEditingController(text: data['phone'] ?? '');
    _locationController = TextEditingController(text: data['location'] ?? '');

    final initialAvatar = data['avatarUrl']?.trim();
    _avatarUrl =
        (initialAvatar != null && initialAvatar.isNotEmpty) ? initialAvatar : null;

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

  Future<void> _handlePhotoAction() async {
    if (_isUploadingAvatar) return;

    final hasPhoto = _avatarUrl != null && _avatarUrl!.trim().isNotEmpty;
    final choice = await showAvatarActionSheet(
      context,
      hasExistingPhoto: hasPhoto,
    );

    if (!mounted || choice == null) return;

    switch (choice) {
      case AvatarActionChoice.camera:
        await _pickAndUploadPhoto(ImageSource.camera);
      case AvatarActionChoice.gallery:
        await _pickAndUploadPhoto(ImageSource.gallery);
      case AvatarActionChoice.remove:
        await _removePhoto();
    }
  }

  Future<void> _pickAndUploadPhoto(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 82,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (picked == null || !mounted) return;

      final fileSize = await File(picked.path).length();
      if (fileSize > _maxAvatarBytes) {
        _showMessage('Profile photo must not exceed 5 MB.');
        return;
      }

      setState(() => _isUploadingAvatar = true);

      final updated = await _repository.uploadAvatar(picked.path);
      if (!mounted) return;

      setState(() {
        _avatarUrl = updated.avatarUrl;
      });
      _showMessage('Profile photo updated.');
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isUploadingAvatar = false);
      }
    }
  }

  Future<void> _removePhoto() async {
    setState(() => _isUploadingAvatar = true);
    try {
      final updated = await _repository.deleteAvatar();
      if (!mounted) return;

      setState(() {
        _avatarUrl = updated.avatarUrl;
      });
      _showMessage('Profile photo removed.');
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isUploadingAvatar = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
                  AppUserAvatar(
                    avatarUrl: _avatarUrl,
                    name: _nameController.text,
                    size: 82,
                    isUploading: _isUploadingAvatar,
                    showEditBadge: true,
                    onTap: _isUploadingAvatar ? null : _handlePhotoAction,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Tap photo to update profile picture',
                    style: AppTypography.caption(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ProfileSectionCard(
                children: [
                  _ProfileInputField(
                    controller: _nameController,
                    label: 'Full Name',
                    icon: PhosphorIconsDuotone.user,
                    validator: _requiredValidator,
                  ),
                  const SizedBox(height: 14),
                  _ProfileInputField(
                    controller: _employeeIdController,
                    label: 'Employee ID',
                    icon: PhosphorIconsDuotone.identificationBadge,
                    enabled: false,
                  ),
                  const SizedBox(height: 14),
                  _ProfileInputField(
                    controller: _positionController,
                    label: 'Position',
                    icon: PhosphorIconsDuotone.briefcase,
                    enabled: false,
                  ),
                  const SizedBox(height: 14),
                  _ProfileInputField(
                    controller: _departmentController,
                    label: 'Department',
                    icon: PhosphorIconsDuotone.usersThree,
                    enabled: false,
                  ),
                  const SizedBox(height: 14),
                  _ProfileInputField(
                    controller: _companyController,
                    label: 'Company',
                    icon: PhosphorIconsDuotone.buildings,
                    enabled: false,
                  ),
                  const SizedBox(height: 14),
                  _ProfileInputField(
                    controller: _workTypeController,
                    label: 'Work Type',
                    icon: PhosphorIconsDuotone.clockCountdown,
                    enabled: false,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ProfileSectionCard(
                children: [
                  _ProfileInputField(
                    controller: _emailController,
                    label: 'Email',
                    icon: PhosphorIconsDuotone.envelopeSimple,
                    keyboardType: TextInputType.emailAddress,
                    validator: _emailValidator,
                  ),
                  const SizedBox(height: 14),
                  _ProfileInputField(
                    controller: _phoneController,
                    label: 'Phone (Optional)',
                    icon: PhosphorIconsDuotone.phone,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                  _ProfileInputField(
                    controller: _locationController,
                    label: 'Location',
                    icon: PhosphorIconsDuotone.mapPin,
                    enabled: false,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ProfilePrimaryButton(
                label: _isSaving ? 'Saving...' : 'Save Changes',
                icon: PhosphorIconsDuotone.floppyDisk,
                isLoading: _isSaving,
                onTap: _isSaving ? () {} : _saveChanges,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Email is not valid';
    }

    return null;
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final updatedProfile = await _repository.updateProfile(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      if (!mounted) return;

      Navigator.of(context).pop(<String, String>{
        'name': updatedProfile.name,
        'employeeId': updatedProfile.employeeId,
        'position': updatedProfile.position,
        'department': updatedProfile.department,
        'company': updatedProfile.company,
        'workType': _formatWorkType(updatedProfile.workType),
        'email': updatedProfile.email,
        'phone': updatedProfile.phone,
        'location': updatedProfile.location,
        'avatarUrl': updatedProfile.avatarUrl ?? '',
      });
    } catch (error) {
      if (!mounted) return;

      final message = error.toString().replaceFirst('Exception: ', '');
      _showMessage(message);
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _formatWorkType(String value) {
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

class _ProfileInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final PhosphorDuotoneIconData icon;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final bool enabled;

  const _ProfileInputField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType = TextInputType.text,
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
      style: AppTypography.bodyBold(
        color: enabled ? AppColors.textDark : AppColors.textSoft,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTypography.caption(),
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: PhosphorIcon(
            icon,
            color: enabled ? AppColors.primary : AppColors.textMuted,
            size: 20,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 44,
          minHeight: 48,
        ),
        filled: true,
        fillColor: enabled ? AppColors.background : AppColors.surfaceAlt,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.danger,
            width: 1.2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.danger,
            width: 1.4,
          ),
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/models/profile_model.dart';
import '../../data/repositories/profile_repository.dart';
import '../widgets/profile_setting_widgets.dart';

class PersonalInformationPage extends StatefulWidget {
  const PersonalInformationPage({super.key});

  @override
  State<PersonalInformationPage> createState() =>
      _PersonalInformationPageState();
}

class _PersonalInformationPageState extends State<PersonalInformationPage> {
  static const int _maxAvatarBytes = 5 * 1024 * 1024;

  final ProfileRepository _repository = const ProfileRepository();
  final ImagePicker _imagePicker = ImagePicker();

  String name = '';
  String employeeId = '';
  String position = '';
  String department = '';
  String company = '';
  String workType = '';
  String email = '';
  String phone = '';
  String location = '';
  String? avatarUrl;

  bool _isLoading = true;
  bool _isUploadingAvatar = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _applyProfile(ProfileModel profile) {
    name = profile.name;
    employeeId = profile.employeeId;
    position = profile.position;
    department = profile.department;
    company = profile.company;
    workType = _formatWorkType(profile.workType);
    email = profile.email;
    phone = profile.phone;
    location = profile.location;
    avatarUrl = profile.avatarUrl;
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final profile = await _repository.getProfile();

      if (!mounted) return;

      setState(() {
        _applyProfile(profile);
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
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

  Future<void> _handlePhotoAction() async {
    if (_isUploadingAvatar) return;

    final hasPhoto = avatarUrl != null && avatarUrl!.trim().isNotEmpty;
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
        _applyProfile(updated);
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
        _applyProfile(updated);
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

  Future<void> _openEditPage() async {
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.editPersonalInformation,
      arguments: <String, String>{
        'name': name,
        'employeeId': employeeId,
        'position': position,
        'department': department,
        'company': company,
        'workType': workType,
        'email': email,
        'phone': phone,
        'location': location,
        'avatarUrl': avatarUrl ?? '',
      },
    );

    if (!mounted) return;

    await _loadProfile();

    if (!mounted || result == null) return;

    _showMessage('Personal information updated.');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const ProfileSettingsScaffold(
        title: 'Personal Information',
        children: [
          AppPageLoadingView(),
        ],
      );
    }

    if (_errorMessage != null) {
      return ProfileSettingsScaffold(
        title: 'Personal Information',
        children: [
          ErrorState(
            message: _errorMessage!,
            retryLabel: AppL10n.t(context, 'retry'),
            onRetry: _loadProfile,
          ),
        ],
      );
    }

    final hasPhoto = avatarUrl != null && avatarUrl!.trim().isNotEmpty;

    return ProfileSettingsScaffold(
      title: 'Personal Information',
      children: [
        ProfileSectionCard(
          children: [
            AppUserAvatar(
              avatarUrl: avatarUrl,
              name: name,
              size: 88,
              isUploading: _isUploadingAvatar,
              showEditBadge: true,
              onTap: _isUploadingAvatar ? null : _handlePhotoAction,
            ),
            const SizedBox(height: 12),
            Text(
              name,
              textAlign: TextAlign.center,
              style: AppTypography.titleLarge(),
            ),
            const SizedBox(height: 4),
            Text(
              position,
              textAlign: TextAlign.center,
              style: AppTypography.caption(),
            ),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              onTap: _isUploadingAvatar ? null : _handlePhotoAction,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.20),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PhosphorIcon(
                      PhosphorIconsDuotone.camera,
                      size: 15,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      hasPhoto ? 'Change Profile Photo' : 'Upload Profile Photo',
                      style: AppTypography.caption(
                        color: AppColors.primaryDark,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const ProfileSectionTitle(
          title: 'Employee Data',
          icon: PhosphorIconsDuotone.identificationCard,
        ),
        ProfileSectionCard(
          children: [
            ProfileInfoTile(
              icon: PhosphorIconsDuotone.identificationBadge,
              title: 'Employee ID',
              value: employeeId,
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: PhosphorIconsDuotone.briefcase,
              title: 'Position',
              value: position,
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: PhosphorIconsDuotone.usersThree,
              title: 'Department',
              value: department,
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: PhosphorIconsDuotone.buildings,
              title: 'Company',
              value: company,
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: PhosphorIconsDuotone.clockCountdown,
              title: 'Work Type',
              value: workType,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const ProfileSectionTitle(
          title: 'Contact',
          icon: PhosphorIconsDuotone.envelopeSimple,
        ),
        ProfileSectionCard(
          children: [
            ProfileInfoTile(
              icon: PhosphorIconsDuotone.envelopeSimple,
              title: 'Email',
              value: email,
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: PhosphorIconsDuotone.phone,
              title: 'Phone',
              value: phone,
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: PhosphorIconsDuotone.mapPin,
              title: 'Location',
              value: location,
            ),
          ],
        ),
        const SizedBox(height: 20),
        ProfilePrimaryButton(
          label: 'Edit Information',
          icon: PhosphorIconsDuotone.pencilSimple,
          onTap: _openEditPage,
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/models/payslip_component_model.dart';
import '../../data/models/payslip_model.dart';
import '../../data/repositories/payslip_repository.dart';

class PayslipPage extends StatefulWidget {
  const PayslipPage({super.key});

  @override
  State<PayslipPage> createState() => _PayslipPageState();
}

class _PayslipPageState extends State<PayslipPage> {
  final PayslipRepository _repository = const PayslipRepository();

  List<PayslipModel> _payslips = [];
  int _selectedIndex = 0;

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPayslip();
  }

  Future<void> _loadPayslip() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final payslips = await _repository.getPayslips();

      if (!mounted) return;

      setState(() {
        _payslips = payslips;
        if (_selectedIndex >= _payslips.length) {
          _selectedIndex = 0;
        }
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppMeshBackground(
        child: SafeArea(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _loadPayslip,
            child: _buildContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const CustomScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppPageLoadingView(),
          ),
        ],
      );
    }

    if (_error != null) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            child: ErrorState(
              message: _error!,
              retryLabel: AppL10n.t(context, 'retry'),
              onRetry: _loadPayslip,
            ),
          ),
        ],
      );
    }

    if (_payslips.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: const [
          _PageHeader(
            title: 'Payslip',
            subtitle: 'Monthly salary information',
          ),
          SizedBox(height: 60),
          EmptyState(
            icon: PhosphorIconsDuotone.receipt,
            title: 'No payslip available',
            subtitle: 'Published payslips will appear here.',
            accentColor: AppColors.purple,
            accentSoftColor: AppColors.purpleSoft,
          ),
        ],
      );
    }

    final payslip = _payslips[_selectedIndex];
    final allHistories = _payslips
        .map(
          (item) => PayslipHistoryModel(
            id: item.id,
            month: item.month,
            amount: item.takeHomePay,
            status: item.status,
          ),
        )
        .toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        const _PageHeader(
          title: 'Payslip',
          subtitle: 'Monthly salary information',
        ),
        const SizedBox(height: 20),
        _PayslipHeroCard(payslip: payslip),
        const SizedBox(height: 14),
        _PayslipBreakdownCard(components: payslip.components),
        const SizedBox(height: 14),
        _HistoryCard(
          histories: allHistories,
          selectedPayslipId: payslip.id,
          onSelect: (id) {
            final index = _payslips.indexWhere((p) => p.id == id);
            if (index >= 0) {
              setState(() {
                _selectedIndex = index;
              });
            }
          },
        ),
      ],
    );
  }
}

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _PageHeader({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppGlassBackButton(),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleLarge(),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTypography.caption(),
              ),
            ],
          ),
        ),
        const IconChip(
          icon: PhosphorIconsDuotone.wallet,
          color: AppColors.purple,
          backgroundColor: AppColors.purpleSoft,
          size: 42,
          iconSize: 21,
          borderRadius: 14,
        ),
      ],
    );
  }
}

class _PayslipHeroCard extends StatelessWidget {
  final PayslipModel payslip;

  const _PayslipHeroCard({
    required this.payslip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        boxShadow: AppShadows.emeraldGlow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GlassCard(
                variant: GlassCardVariant.emeraldHero,
                borderRadius: AppRadius.pill,
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PhosphorIcon(
                      PhosphorIconsDuotone.calendarDots,
                      size: 13,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      payslip.month,
                      style: AppTypography.caption(color: Colors.white).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              StatusChip.forStatus(payslip.status),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Take Home Pay',
            style: AppTypography.caption(
              color: Colors.white.withValues(alpha: 0.85),
            ).copyWith(fontSize: 13),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _formatCurrency(payslip.takeHomePay),
              style: AppTypography.display(color: Colors.white).copyWith(
                fontSize: 32,
                letterSpacing: -0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PayslipBreakdownCard extends StatelessWidget {
  final List<PayslipComponentModel> components;

  const _PayslipBreakdownCard({
    required this.components,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            icon: PhosphorIconsDuotone.receipt,
            iconColor: AppColors.purple,
            iconBgColor: AppColors.purpleSoft,
            title: 'Salary Breakdown',
          ),
          const SizedBox(height: 14),
          if (components.isEmpty)
            Text(
              'No salary breakdown available.',
              style: AppTypography.caption(),
            )
          else
            ...components.map(
              (item) => _BreakdownRow(component: item),
            ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  final PayslipComponentModel component;

  const _BreakdownRow({
    required this.component,
  });

  @override
  Widget build(BuildContext context) {
    final isDeduction = component.type == 'deduction';
    final isBasic = component.label.toLowerCase().contains('basic');

    final PhosphorDuotoneIconData icon;
    final Color iconColor;
    final Color softColor;

    if (isDeduction) {
      icon = PhosphorIconsDuotone.trendDown;
      iconColor = AppColors.statusRejected;
      softColor = AppColors.statusRejectedSoft;
    } else if (isBasic) {
      icon = PhosphorIconsDuotone.wallet;
      iconColor = AppColors.primaryDark;
      softColor = AppColors.primaryLight;
    } else {
      icon = PhosphorIconsDuotone.trendUp;
      iconColor = AppColors.purple;
      softColor = AppColors.purpleSoft;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          IconChip(
            icon: icon,
            color: iconColor,
            backgroundColor: softColor,
            size: 36,
            iconSize: 18,
            borderRadius: 11,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              component.label,
              style: AppTypography.bodyBold().copyWith(fontSize: 13),
            ),
          ),
          Text(
            '${isDeduction ? '-' : '+'}${_formatCurrency(component.amount)}',
            style: AppTypography.tabular(
              size: 13,
              weight: FontWeight.w800,
              color: isDeduction ? AppColors.statusRejected : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final List<PayslipHistoryModel> histories;
  final String selectedPayslipId;
  final ValueChanged<String> onSelect;

  const _HistoryCard({
    required this.histories,
    required this.selectedPayslipId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            icon: PhosphorIconsDuotone.clockCounterClockwise,
            iconColor: AppColors.purple,
            iconBgColor: AppColors.purpleSoft,
            title: 'Payslip History',
          ),
          const SizedBox(height: 14),
          if (histories.isEmpty)
            Text(
              'No previous payslips yet.',
              style: AppTypography.caption(),
            )
          else
            ...histories.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _HistoryItem(
                  item: item,
                  isSelected: item.id == selectedPayslipId,
                  onTap: () => onSelect(item.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final PayslipHistoryModel item;
  final bool isSelected;
  final VoidCallback onTap;

  const _HistoryItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.30)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            IconChip(
              icon: PhosphorIconsDuotone.receipt,
              color: isSelected ? AppColors.primaryDark : AppColors.purple,
              backgroundColor:
                  isSelected ? Colors.white : AppColors.purpleSoft,
              size: 38,
              iconSize: 18,
              borderRadius: 12,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.month,
                style: AppTypography.bodyBold().copyWith(fontSize: 13),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatCurrency(item.amount),
                  style: AppTypography.tabular(
                    size: 13,
                    weight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                StatusChip.forStatus(item.status),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _formatCurrency(int value) {
  final text = value.toString();
  final buffer = StringBuffer();

  for (int i = 0; i < text.length; i++) {
    final reverseIndex = text.length - i;
    buffer.write(text[i]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) {
      buffer.write('.');
    }
  }

  return 'Rp$buffer';
}

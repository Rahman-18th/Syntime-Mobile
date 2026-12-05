import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_surface_card.dart';
import '../../data/models/payslip_component_model.dart';
import '../../data/models/payslip_model.dart';
import '../../data/repositories/payslip_repository.dart';

class PayslipPage extends StatefulWidget {
  const PayslipPage({super.key});

  @override
  State<PayslipPage> createState() =>
      _PayslipPageState();
}

class _PayslipPageState extends State<PayslipPage> {
  final PayslipRepository _repository =
  const PayslipRepository();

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
      final payslips =
      await _repository.getPayslips();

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
        _error = error
            .toString()
            .replaceFirst(
          'Exception: ',
          '',
        );

        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadPayslip,
          child: _buildContent(),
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
        physics:
        const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            child: Center(
              child: Padding(
                padding:
                const EdgeInsets.all(
                  24,
                ),
                child: Column(
                  mainAxisSize:
                  MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons
                          .error_outline_rounded,
                      size: 48,
                      color: AppColors
                          .statusRejected,
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    Text(
                      _error!,
                      textAlign:
                      TextAlign.center,
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    FilledButton.icon(
                      onPressed:
                      _loadPayslip,
                      icon: const Icon(
                        Icons
                            .refresh_rounded,
                      ),
                      label:
                      const Text(
                        'Retry',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (_payslips.isEmpty) {
      return ListView(
        physics:
        const AlwaysScrollableScrollPhysics(),
        padding:
        const EdgeInsets.fromLTRB(
          12,
          16,
          12,
          32,
        ),
        children: const [
          _PageHeader(
            title: 'Payslip',
            subtitle:
            'Monthly salary information',
          ),

          SizedBox(
            height: 100,
          ),

          _EmptyPayslipState(),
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
      physics:
      const AlwaysScrollableScrollPhysics(),
      padding:
      const EdgeInsets.fromLTRB(
        12,
        16,
        12,
        32,
      ),
      children: [
        const _PageHeader(
          title: 'Payslip',
          subtitle:
          'Monthly salary information',
        ),

        const SizedBox(
          height: 22,
        ),

        _PayslipHeroCard(
          payslip: payslip,
        ),

        const SizedBox(
          height: 12,
        ),

        _PayslipBreakdownCard(
          components:
          payslip.components,
        ),

        const SizedBox(
          height: 12,
        ),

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
      crossAxisAlignment:
      CrossAxisAlignment.center,
      children: [
        InkWell(
          borderRadius:
          BorderRadius.circular(999),
          onTap: () =>
              Navigator.of(context).pop(),
          child: const Padding(
            padding:
            EdgeInsets.all(8),
            child: Icon(
              Icons.arrow_back_rounded,
              color:
              AppColors.textDark,
              size: 26,
            ),
          ),
        ),

        const SizedBox(
          width: 14,
        ),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              Text(
                title,
                style:
                const TextStyle(
                  color:
                  AppColors.textDark,
                  fontSize: 22,
                  fontWeight:
                  FontWeight.w900,
                  letterSpacing:
                  -0.3,
                ),
              ),

              const SizedBox(
                height: 4,
              ),

              Text(
                subtitle,
                style:
                const TextStyle(
                  color:
                  AppColors.textSoft,
                  fontSize: 12,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PayslipHeroCard
    extends StatelessWidget {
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
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0E885E),
            AppColors.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.hero),
        boxShadow: AppShadows.emeraldGlow,
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            payslip.month,
            style:
            const TextStyle(
              color:
              Colors.white70,
              fontSize: 13,
              fontWeight:
              FontWeight.w700,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          const Text(
            'Take Home Pay',
            style:
            TextStyle(
              color:
              Colors.white,
              fontSize: 16,
              fontWeight:
              FontWeight.w700,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(
            _formatCurrency(
              payslip.takeHomePay,
            ),
            style:
            const TextStyle(
              color:
              Colors.white,
              fontSize: 30,
              fontWeight:
              FontWeight.w900,
              letterSpacing:
              -0.6,
            ),
          ),

          const SizedBox(
            height: 18,
          ),

          Container(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 7,
            ),
            decoration:
            BoxDecoration(
              color:
              AppColors
                  .statusApprovedSoft,
              borderRadius:
              BorderRadius.circular(
                999,
              ),
            ),
            child: Text(
              payslip.status,
              style:
              const TextStyle(
                color:
                AppColors
                    .statusApproved,
                fontSize: 11,
                fontWeight:
                FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PayslipBreakdownCard
    extends StatelessWidget {
  final List<PayslipComponentModel>
  components;

  const _PayslipBreakdownCard({
    required this.components,
  });

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const _CardTitle(
            title:
            'Salary Breakdown',
          ),

          const SizedBox(
            height: 16,
          ),

          if (components.isEmpty)
            const Text(
              'No salary breakdown available.',
              style: TextStyle(
                color:
                AppColors.textSoft,
                fontSize: 13,
                fontWeight:
                FontWeight.w700,
              ),
            )
          else
            ...components.map(
                  (item) =>
                  _BreakdownRow(
                    component: item,
                  ),
            ),
        ],
      ),
    );
  }
}

class _BreakdownRow
    extends StatelessWidget {
  final PayslipComponentModel component;

  const _BreakdownRow({
    required this.component,
  });

  @override
  Widget build(BuildContext context) {
    final isDeduction =
        component.type ==
            'deduction';

    return Padding(
      padding:
      const EdgeInsets.only(
        bottom: 13,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              component.label,
              style:
              const TextStyle(
                color:
                AppColors.textSoft,
                fontSize: 13,
                fontWeight:
                FontWeight.w700,
              ),
            ),
          ),

          Text(
            '${isDeduction ? '-' : ''}'
                '${_formatCurrency(component.amount)}',
            style:
            TextStyle(
              color:
              isDeduction
                  ? AppColors
                  .statusRejected
                  : AppColors
                  .textDark,
              fontSize: 13,
              fontWeight:
              FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard
    extends StatelessWidget {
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
    return _WhiteCard(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const _CardTitle(
            title:
            'Payslip History',
          ),

          const SizedBox(
            height: 14,
          ),

          if (histories.isEmpty)
            const Text(
              'No previous payslips yet.',
              style: TextStyle(
                color:
                AppColors.textSoft,
                fontSize: 13,
                fontWeight:
                FontWeight.w700,
              ),
            )
          else
            ...histories.map(
                  (item) =>
                  Padding(
                    padding:
                    const EdgeInsets.only(
                      bottom: 10,
                    ),
                    child:
                    _HistoryItem(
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

class _HistoryItem
    extends StatelessWidget {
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
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor:
              AppColors.primaryLight,
              child: Icon(
                Icons
                    .receipt_long_rounded,
                color:
                AppColors.primaryDark,
                size: 18,
              ),
            ),

            const SizedBox(
              width: 12,
            ),

            Expanded(
              child: Text(
                item.month,
                style:
                const TextStyle(
                  color:
                  AppColors.textDark,
                  fontSize: 13,
                  fontWeight:
                  FontWeight.w900,
                ),
              ),
            ),

            Column(
              crossAxisAlignment:
              CrossAxisAlignment.end,
              children: [
                Text(
                  _formatCurrency(
                    item.amount,
                  ),
                  style:
                  const TextStyle(
                    color:
                    AppColors.textDark,
                    fontSize: 13,
                    fontWeight:
                    FontWeight.w900,
                  ),
                ),

                const SizedBox(
                  height: 3,
                ),

                Text(
                  item.status,
                  style:
                  const TextStyle(
                    color:
                    AppColors
                        .statusApproved,
                    fontSize: 10,
                    fontWeight:
                    FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPayslipState
    extends StatelessWidget {
  const _EmptyPayslipState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        children: [
          Icon(
            Icons
                .receipt_long_outlined,
            size: 54,
            color:
            AppColors.textMuted,
          ),

          SizedBox(
            height: 14,
          ),

          Text(
            'No payslip available',
            style:
            TextStyle(
              color:
              AppColors.textDark,
              fontSize: 16,
              fontWeight:
              FontWeight.w900,
            ),
          ),

          SizedBox(
            height: 6,
          ),

          Text(
            'Published payslips will appear here.',
            textAlign:
            TextAlign.center,
            style:
            TextStyle(
              color:
              AppColors.textSoft,
              fontSize: 12,
              fontWeight:
              FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _WhiteCard extends StatelessWidget {
  final Widget child;

  const _WhiteCard({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: child,
    );
  }
}

class _CardTitle
    extends StatelessWidget {
  final String title;

  const _CardTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style:
      const TextStyle(
        color:
        AppColors.textDark,
        fontSize: 17,
        fontWeight:
        FontWeight.w900,
      ),
    );
  }
}

String _formatCurrency(
    int value,
    ) {
  final text =
  value.toString();

  final buffer =
  StringBuffer();

  for (
  int i = 0;
  i < text.length;
  i++
  ) {
    final reverseIndex =
        text.length - i;

    buffer.write(
      text[i],
    );

    if (
    reverseIndex > 1 &&
        reverseIndex % 3 == 1
    ) {
      buffer.write('.');
    }
  }

  return 'Rp$buffer';
}
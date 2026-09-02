import 'payslip_component_model.dart';

class PayslipModel {
  final String id;
  final String month;
  final String status;

  final int basicSalary;
  final int totalIncome;
  final int totalDeduction;
  final int takeHomePay;

  final int periodMonth;
  final int periodYear;

  final List<PayslipComponentModel> components;
  final List<PayslipHistoryModel> histories;

  const PayslipModel({
    required this.id,
    required this.month,
    required this.status,
    required this.basicSalary,
    required this.totalIncome,
    required this.totalDeduction,
    required this.takeHomePay,
    required this.periodMonth,
    required this.periodYear,
    required this.components,
    required this.histories,
  });

  factory PayslipModel.fromJson(
      Map<String, dynamic> json, {
        List<PayslipHistoryModel> histories = const [],
      }) {
    final periodMonth =
        int.tryParse(
          json['periodMonth']?.toString() ?? '',
        ) ??
            0;

    final periodYear =
        int.tryParse(
          json['periodYear']?.toString() ?? '',
        ) ??
            0;

    final basicSalary =
    _toInt(json['basicSalary']);

    final totalIncome =
    _toInt(json['totalIncome']);

    final totalDeduction =
    _toInt(json['totalDeduction']);

    final takeHomePay =
    _toInt(json['takeHomePay']);

    final allowance =
    (totalIncome - basicSalary)
        .clamp(0, totalIncome);

    final components = [
      PayslipComponentModel(
        label: 'Basic Salary',
        amount: basicSalary,
        type: 'income',
      ),

      if (allowance > 0)
        PayslipComponentModel(
          label: 'Additional Income',
          amount: allowance,
          type: 'income',
        ),

      PayslipComponentModel(
        label: 'Deduction',
        amount: totalDeduction,
        type: 'deduction',
      ),
    ];

    return PayslipModel(
      id: json['id']?.toString() ?? '',

      month: _monthName(
        periodMonth,
        periodYear,
      ),

      status: _formatStatus(
        json['status']?.toString() ?? '',
      ),

      basicSalary: basicSalary,
      totalIncome: totalIncome,
      totalDeduction: totalDeduction,
      takeHomePay: takeHomePay,

      periodMonth: periodMonth,
      periodYear: periodYear,

      components: components,
      histories: histories,
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.round();
    }

    return double.tryParse(
      value.toString(),
    )
        ?.round() ??
        0;
  }

  static String _monthName(
      int month,
      int year,
      ) {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    if (month < 1 ||
        month > 12) {
      return year > 0
          ? year.toString()
          : '-';
    }

    return '${months[month]} $year';
  }

  static String _formatStatus(
      String status,
      ) {
    switch (status.toLowerCase()) {
      case 'published':
        return 'Published';

      case 'draft':
        return 'Draft';

      default:
        if (status.isEmpty) {
          return '-';
        }

        return status;
    }
  }
}

class PayslipHistoryModel {
  final String id;
  final String month;
  final int amount;
  final String status;

  const PayslipHistoryModel({
    required this.id,
    required this.month,
    required this.amount,
    required this.status,
  });

  factory PayslipHistoryModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final periodMonth =
        int.tryParse(
          json['periodMonth']?.toString() ?? '',
        ) ??
            0;

    final periodYear =
        int.tryParse(
          json['periodYear']?.toString() ?? '',
        ) ??
            0;

    return PayslipHistoryModel(
      id: json['id']?.toString() ?? '',

      month: PayslipModel._monthName(
        periodMonth,
        periodYear,
      ),

      amount:
      PayslipModel._toInt(
        json['takeHomePay'],
      ),

      status:
      PayslipModel._formatStatus(
        json['status']?.toString() ?? '',
      ),
    );
  }
}
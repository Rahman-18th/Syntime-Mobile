import 'payslip_component_model.dart';

class PayslipModel {
  final String month;
  final String status;
  final List<PayslipComponentModel> components;
  final List<PayslipHistoryModel> histories;

  const PayslipModel({
    required this.month,
    required this.status,
    required this.components,
    required this.histories,
  });

  int get takeHomePay {
    return components.fold(0, (total, item) {
      if (item.type == 'deduction') {
        return total - item.amount;
      }

      return total + item.amount;
    });
  }
}

class PayslipHistoryModel {
  final String month;
  final int amount;
  final String status;

  const PayslipHistoryModel({
    required this.month,
    required this.amount,
    required this.status,
  });
}
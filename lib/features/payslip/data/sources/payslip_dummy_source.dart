import '../models/payslip_component_model.dart';
import '../models/payslip_model.dart';

class PayslipDummySource {
  const PayslipDummySource();

  PayslipModel getCurrentPayslip() {
    return const PayslipModel(
      month: 'November 2026',
      status: 'Paid',
      components: [
        PayslipComponentModel(
          label: 'Basic Salary',
          amount: 6500000,
          type: 'income',
        ),
        PayslipComponentModel(
          label: 'Allowance',
          amount: 1250000,
          type: 'income',
        ),
        PayslipComponentModel(
          label: 'Overtime',
          amount: 350000,
          type: 'income',
        ),
        PayslipComponentModel(
          label: 'Deduction',
          amount: 475000,
          type: 'deduction',
        ),
      ],
      histories: [
        PayslipHistoryModel(
          month: 'October 2026',
          amount: 7425000,
          status: 'Paid',
        ),
        PayslipHistoryModel(
          month: 'September 2026',
          amount: 7350000,
          status: 'Paid',
        ),
      ],
    );
  }
}
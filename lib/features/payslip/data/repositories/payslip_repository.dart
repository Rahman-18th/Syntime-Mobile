import '../models/payslip_model.dart';
import '../sources/payslip_dummy_source.dart';

class PayslipRepository {
  final PayslipDummySource source;

  const PayslipRepository({
    this.source = const PayslipDummySource(),
  });

  PayslipModel getCurrentPayslip() {
    return source.getCurrentPayslip();
  }
}
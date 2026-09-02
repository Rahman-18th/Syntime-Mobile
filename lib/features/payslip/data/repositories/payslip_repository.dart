import '../models/payslip_model.dart';
import '../sources/payslip_remote_source.dart';

class PayslipRepository {
  final PayslipRemoteSource source;

  const PayslipRepository({
    this.source =
    const PayslipRemoteSource(),
  });

  Future<PayslipModel?>
  getCurrentPayslip() {
    return source.getCurrentPayslip();
  }

  Future<List<PayslipModel>>
  getPayslips() {
    return source.getPayslips();
  }
}
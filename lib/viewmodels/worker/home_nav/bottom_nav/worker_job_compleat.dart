class WorkerJobCompletedModel {
  final String agreedPrice;
  final String platformFee;
  final String netEarning;
  final String platformFeeLabel;
  final String urduPlatformFeeLabel;

  const WorkerJobCompletedModel({
    this.agreedPrice = 'Rs 0',
    this.platformFee = '- Rs 0',
    this.netEarning = 'Rs 0',
    this.platformFeeLabel = 'Platform Fee (5%)',
    this.urduPlatformFeeLabel = 'پلیٹ فارم فیس (5%)',
  });
}

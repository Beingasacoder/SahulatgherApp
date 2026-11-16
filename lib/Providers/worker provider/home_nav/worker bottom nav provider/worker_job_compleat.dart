class WorkerJobCompletedModel {
  final String agreedPrice;
  final String platformFee;
  final String netEarning;
  final String platformFeeLabel;
  final String urduPlatformFeeLabel;

  const WorkerJobCompletedModel({
    this.agreedPrice = 'Rs 3,500',
    this.platformFee = '- Rs 175',
    this.netEarning = 'Rs 3,325',
    this.platformFeeLabel = 'Platform Fee (5%)',
    this.urduPlatformFeeLabel = 'پلیٹ فارم فیس (5%)',
  });
}

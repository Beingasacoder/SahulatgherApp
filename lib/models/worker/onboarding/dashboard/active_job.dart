class WorkerActiveJobModel {
  final String id;
  final String clientName;
  final String serviceTitle;
  final String? urduServiceTitle;
  final String location;
  final String? urduLocation;
  final String scheduledTime;
  final String? urduScheduledTime;
  final String price;
  final String? urduPrice;
  final String status;
  final String? urduStatus;
  final bool isInProgress;

  const WorkerActiveJobModel({
    required this.id,
    required this.clientName,
    required this.serviceTitle,
    this.urduServiceTitle,
    required this.location,
    this.urduLocation,
    required this.scheduledTime,
    this.urduScheduledTime,
    required this.price,
    this.urduPrice,
    required this.status,
    this.urduStatus,
    required this.isInProgress,
  });

  String localizedServiceTitle(bool isUrdu) =>
      isUrdu && urduServiceTitle != null ? urduServiceTitle! : serviceTitle;

  String localizedLocation(bool isUrdu) =>
      isUrdu && urduLocation != null ? urduLocation! : location;

  String localizedScheduledTime(bool isUrdu) =>
      isUrdu && urduScheduledTime != null ? urduScheduledTime! : scheduledTime;

  String localizedPrice(bool isUrdu) =>
      isUrdu && urduPrice != null ? urduPrice! : price;

  String localizedStatus(bool isUrdu) =>
      isUrdu && urduStatus != null ? urduStatus! : status;
}

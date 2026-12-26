// نموذج خريطة تجريبي للواجهة؛ لا يقابله DTO مستقل في الباك اند.
class CityReport {
  final String id;
  final String title;
  final String department;
  final String status;
  final String location;
  final String date;

  final double? latitude;
  final double? longitude;

  const CityReport(
    this.id,
    this.title,
    this.department,
    this.status,
    this.location,
    this.date, {
    this.latitude,
    this.longitude,
  });

  bool get hasLocation =>
      latitude != null &&
      longitude != null &&
      latitude!.isFinite &&
      longitude!.isFinite &&
      latitude! >= -90 &&
      latitude! <= 90 &&
      longitude! >= -180 &&
      longitude! <= 180;
}

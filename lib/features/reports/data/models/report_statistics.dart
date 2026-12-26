/// إحصاءات مشتقة محلياً للواجهة؛ لا يقابل هذا النموذج DTO مستقل حالياً.
class ReportStatistics {
 final int totalReports,completedReports,rejectedReports,underreviewReports,inprogressReports;
 factory ReportStatistics.fromJson(Map value)=>ReportStatistics(totalReports:value['totalReports'],completedReports:value['completedReports'],rejectedReports:value['rejectedReports'],underreviewReports:value['underreviewReports'],inprogressReports:value['inprogressReports']);
 ReportStatistics({required this.totalReports,required this.completedReports,required this.rejectedReports,required this.underreviewReports,required this.inprogressReports});
}

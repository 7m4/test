import 'package:fix_my_city_application/features/admin/data/models/region_names.dart';
import 'package:fix_my_city_application/features/admin/data/models/report_type.dart';
int? _regionId(dynamic value) {
 final n=int.tryParse('$value');if(n!=null)return n;
 const names=['Amman','Zarqa','Irbid','Balqa','Madaba','Mafraq','Jerash','Ajloun','Karak','Tafilah','Maan','Aqaba'];
 final i=names.indexWhere((x)=>x.toLowerCase()=='$value'.toLowerCase());return i<0?null:i+1;
}
/// نموذج عرض تجريبي للجهة، وليس DTO مطابقاً للخادم.
/// manager و active خصائص عرض مؤقتة؛ راجعها عند ربط DTOs المؤسسة.
class Department {
 const Department({required this.id,required this.name,required this.description,required this.manager,required this.active,required this.supportedIssuesCount,this.regions=const [],this.issues=const []});
 final int id; final String name; final String description;
 // قيمة اسم مدير واحدة مؤقتة؛ DTO المؤسسة يدعم قائمة المسؤولين.
 final String manager;
 // حالة العرض الحالية غير موثقة في DTO المعتمد لهذه الواجهة.
 final bool active;
 final int supportedIssuesCount; final List<int> regions; final List<ReportType> issues;
 factory Department.fromRow(Map<String,dynamic> row)=>Department(id:row['id'] as int,name:row['organizationName']?.toString()??'',description:row['organizationDescription']?.toString()??'',manager:row['managerName']?.toString()??'',active:row['isActive']==true,supportedIssuesCount:row['supportedIssuesCount'] as int? ??0);
 factory Department.fromDetails(Department row,Map<String,dynamic> data) {
  final issues=(data['issues'] as List? ??[]).whereType<Map>().map((x)=>ReportType.fromJson(Map<String,dynamic>.from(x))).toList();
  final regions=(data['regions'] as List? ??[]).map(_regionId).whereType<int>().toList();
  return Department(id:row.id,name:data['name']?.toString()??row.name,description:data['description']?.toString()??'',manager:data['managerName']?.toString()??'',active:row.active,supportedIssuesCount:issues.length,issues:issues,regions:regions);
 }
 Department withActive(bool value)=>Department(id:id,name:name,description:description,manager:manager,active:value,supportedIssuesCount:supportedIssuesCount,regions:regions,issues:issues);
}

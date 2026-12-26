import 'issue_option.dart';
import 'organization_option.dart';
class CreationOptions {
  final List<OrganizationOption> organizations; final List<IssueOption> issues; final int? regionNo;
  const CreationOptions(this.organizations,this.issues,this.regionNo);
  CreationOptions forTransfer({int? currentOrganizationId,String? currentOrganizationName}) {
    final eligible=organizations.where((o)=>o.id!=currentOrganizationId&&(currentOrganizationId!=null||o.name!=currentOrganizationName)&&issues.any((i)=>i.organizationId==o.id)).toList();
    final ids=eligible.map((o)=>o.id).toSet();
    return CreationOptions(eligible,issues.where((i)=>ids.contains(i.organizationId)).toList(),regionNo);
  }
}
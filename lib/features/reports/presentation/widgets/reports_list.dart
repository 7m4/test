// عنصر عرض قابل لإعادة الاستخدام ضمن بلاغات المواطن؛ يستقبل مدخلاته عبر Constructor.
import 'package:fix_my_city_ui/features/home/presentation/widgets/report_list_item_row.dart';
import 'package:fix_my_city_ui/features/reports/presentation/widgets/reports_states.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_ui/core/theme/app_spacing.dart';
import 'package:fix_my_city_ui/repositories/reports_repository.dart';
import 'package:fix_my_city_ui/features/reports/presentation/screens/report_details_screen.dart';

class ReportsList extends StatelessWidget {
  const ReportsList({
    super.key,
    required this.reports,
    required this.controller,
    required this.onRefresh,
    required this.isLoadingMore,
    required this.hasMore,
    required this.loadMoreError,
    required this.onLoadMore,
  });

  final List<UserReportListItem> reports;
  final ScrollController controller;
  final Future<void> Function() onRefresh;
  final bool isLoadingMore;
  final bool hasMore;
  final String? loadMoreError;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView.builder(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.gap100,
      ),
      itemCount: reports.length + 1,
      itemBuilder: (context, index) {
        if (index == reports.length) {
          return ReportsFooter(
            loading: isLoadingMore,
            hasMore: hasMore,
            error: loadMoreError,
            onRetry: onLoadMore,
          );
        }
        final item = reports[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.gap7),
          child: ReportListItemRow(
            issueType: "${item.issueTypeId}",
            trackingNumber: item.trackingNumber,
            status: item.status,
            dateTime: item.formattedDate,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReportDetailsScreen(report: {'id': item.id}),
              ),
            ),
          ),
        );
      },
    ),
  );
}

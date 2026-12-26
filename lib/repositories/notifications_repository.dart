import 'package:fix_my_city_ui/core/testing/test_data_loader.dart';

class NotificationsRepository {
  const NotificationsRepository();
  Future<List<Map<String, dynamic>>> getNotifications({
    required int page,
    required int size,
  }) async {
    final items = await TestDataLoader.loadList('notifications.json');
    final rows = items
        .map((x) => {...x, 'createdAt': x['createdAt'] ?? x['date'] ?? ''})
        .toList();
    final start = (page - 1) * size;
    if (start >= rows.length) return [];
    return rows.skip(start).take(size).toList();
  }
}

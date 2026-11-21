import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/course_model.dart';
import 'local_course_data_source.dart';

/// Remote implementation of [CourseDataSource] that fetches course catalogs
/// from the backend via the centralized [ApiClient].
class RemoteCourseDataSource implements CourseDataSource {
  final ApiClient apiClient;

  const RemoteCourseDataSource({required this.apiClient});

  @override
  Future<List<CourseModel>> getCourses() async {
    final response = await apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.courses,
    );

    final data = response.data?['data'] as List<dynamic>? ?? [];
    return data
        .map((item) => CourseModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

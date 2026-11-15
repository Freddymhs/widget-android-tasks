import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../3_utils/app_constants.dart';
import '../../../3_utils/config/env_config.dart';
import '../../../3_utils/errors/exceptions.dart';
import '../../models/task_model.dart';

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasks();
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final http.Client client;

  TaskRemoteDataSourceImpl({http.Client? client})
      : client = client ?? http.Client();

  @override
  Future<List<TaskModel>> getTasks() async {
    final uri = Uri.parse(AppConstants.tasksEndpoint);
    try {
      final headers = {AppConstants.apiKeyHeader: EnvConfig.tasksApiKey};
      final response = await client
          .get(uri, headers: headers)
          .timeout(AppConstants.httpTimeout);
      if (response.statusCode != 200) {
        throw ServerException(
          message: 'Error del servidor: ${response.statusCode}',
        );
      }
      final json = jsonDecode(response.body) as List<dynamic>;
      return json
          .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ServerException {
      rethrow;
    } catch (e) {
      throw NetworkException(
        message: 'No se pudo conectar al servidor',
        originalException: e,
      );
    }
  }
}

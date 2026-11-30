import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../3_utils/app_constants.dart';
import '../../../3_utils/errors/exceptions.dart';
import '../../models/task_model.dart';

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasks();
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final http.Client client;
  final String Function() apiKey;
  final Uri endpoint;

  TaskRemoteDataSourceImpl({
    required this.apiKey,
    Uri? endpoint,
    http.Client? client,
  })  : endpoint = endpoint ?? Uri.parse(AppConstants.tasksEndpoint),
        client = client ?? http.Client();

  @override
  Future<List<TaskModel>> getTasks() async {
    try {
      final headers = {AppConstants.apiKeyHeader: apiKey()};
      final response = await client
          .get(endpoint, headers: headers)
          .timeout(AppConstants.httpTimeout);
      if (response.statusCode != 200) {
        throw ServerException(
          message: 'Error del servidor: ${response.statusCode}',
        );
      }
      // JSON es UTF-8; `body` asume latin1 si falta el charset.
      final body = utf8.decode(response.bodyBytes);
      final json = jsonDecode(body) as List<dynamic>;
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

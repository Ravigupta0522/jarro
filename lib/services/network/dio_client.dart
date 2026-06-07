// ignore_for_file: avoid_print

import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:dio/dio.dart' as dio;
import 'package:vfoods/core/helpers/exports.dart';

// Import the ErrorHandler class

class DioClient {
  static final DioClient _instance = DioClient._internal();
  late Dio _dio;
  Dio get dioInstance => _dio;
  late ApiService apiService;

  factory DioClient() {
    return _instance;
  }

  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
    // _dio.options.validateStatus = (status) => true; // Accept All codes

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (options.data is! dio.FormData) {
          options.headers["Content-Type"] = "application/json";
        }
        final token = StorageService().accessToken;
        if (token != null && token.isNotEmpty) {
          options.headers["Authorization"] = "Bearer $token";
        }
        DateTime startTime = DateTime.now();
        options.extra["startTime"] = startTime;

        debugPrint(
            '====================================================================');
        debugPrint("🚀 API Request: ${options.method} ${options.uri}");
        debugPrint("🔀 Headers: ${options.headers}");
        if (options.data is dio.FormData) {
          final formData = options.data as dio.FormData;

          // Extract fields
          final fields = {
            for (final entry in formData.fields) entry.key: entry.value,
          };

          // Extract files
          final files = {
            for (final entry in formData.files)
              entry.key: entry.value.filename ?? "unknown file"
          };

          log("📦 FormData Fields: $fields");
          log("📂 FormData Files: $files");
        } else {
          log("📦 Data: ${options.data}");
        }

        handler.next(options);
      },
      onResponse: (response, handler) {
        DateTime startTime = response.requestOptions.extra["startTime"];
        DateTime endTime = DateTime.now();
        Duration executionTime = endTime.difference(startTime);

        log('====================================================================');
        log("✅ API Response (${executionTime.inMilliseconds} ms):${response.requestOptions.method} ${response.statusCode}   ${response.requestOptions.uri}");
        log("📥 Data: ${response.data}");
        handler.next(response);
      },
      onError: (DioException e, handler) async {
        DateTime startTime =
            e.requestOptions.extra["startTime"] ?? DateTime.now();
        DateTime endTime = DateTime.now();
        Duration executionTime = endTime.difference(startTime);

        debugPrint(
            '====================================================================');
        debugPrint(
            "❌ API Error (${executionTime.inMilliseconds} ms): ${e.requestOptions.uri}");
        debugPrint("🛑 Status Code: ${e.response?.statusCode}");
        final statusCode = e.response?.statusCode;
        if (statusCode == 401 &&
            e.response?.data?['msg'] == "Token is not valid") {
          final newToken = await Get.find<AuthController>().refreshToken();
          if (newToken != null) {
            // Retry the failed request
            final options = e.requestOptions;
            options.headers["Authorization"] = "Bearer $newToken";

            try {
              final cloneReq = await _dio.fetch(options);
              return handler.resolve(cloneReq);
            } catch (err) {
              return handler.reject(err as DioException);
            }
          } else {
            // Token refresh failed - maybe force logout
            return handler.reject(e);
          }
        }
        return handler.reject(e);
      },
    ));

    apiService = ApiService(_dio, baseUrl: AppConstants.baseUrl);
  }
}

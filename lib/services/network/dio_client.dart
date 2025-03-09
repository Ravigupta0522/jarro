import 'package:dio/dio.dart';
import 'api_service.dart';

class DioClient {
  static final DioClient _instance =
      DioClient._internal(); // Singleton instance
  late Dio _dio;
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

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        options.headers["Content-Type"] = "application/json";
        DateTime startTime = DateTime.now();
        options.extra["startTime"] = startTime;

        print(
            '====================================================================');
        print("🚀 API Request: ${options.method} ${options.uri}");
        print("🔀 Headers: ${options.headers}");
        print("📦 Data: ${options.data}");

        handler.next(options);
      },
      onResponse: (response, handler) {
        DateTime startTime = response.requestOptions.extra["startTime"];
        DateTime endTime = DateTime.now();
        Duration executionTime = endTime.difference(startTime);

        print(
            '====================================================================');
        print(
            "✅ API Response (${executionTime.inMilliseconds} ms): ${response.requestOptions.uri}");
        print("📥 Data: ${response.data}");

        handler.next(response);
      },
      onError: (DioException e, handler) {
        DateTime startTime =
            e.requestOptions.extra["startTime"] ?? DateTime.now();
        DateTime endTime = DateTime.now();
        Duration executionTime = endTime.difference(startTime);

        print(
            '====================================================================');
        print(
            "❌ API Error (${executionTime.inMilliseconds} ms): ${e.requestOptions.uri}");
        print("🛑 Message: ${e.message}");
        return handler.next(e);
      },
    ));

    apiService = ApiService(_dio);
  }
}

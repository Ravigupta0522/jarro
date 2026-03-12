// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:vfoods/core/helpers/exports.dart'; // Required for kIsWeb

class ErrorHandler {
  static void handleError(dynamic error, {StackTrace? stackTrace}) {
    Helpers.dismissLoadingWidget();
    String errorMessage = AppStrings.someThingWentWrong.tr;
    print('*****************************************');
    print('❌Error Handler $error');

    // Log error to Firebase Crashlytics
    _logToCrashlytics(error, stackTrace);

    if (error is DioException) {
      errorMessage = _handleDioError(error);
    } else if (!kIsWeb && error is SocketException) {
      errorMessage = AppStrings.noInternetError.tr;
    } else if (error is PlatformException) {
      errorMessage = error.message ?? AppStrings.someThingWentWrong.tr;
    } else if (error is MissingPluginException) {
      errorMessage = AppStrings.pluginMissingError.tr;
    } else if (error is FormatException) {
      errorMessage = AppStrings.invalidFormatError.tr;
    } else if (error is AssertionError) {
      errorMessage = "Assertion failed: ${error.message}";
    } else if (error is TypeError) {
      errorMessage = AppStrings.typeMismatchError.tr;
    } else if (error is ArgumentError) {
      errorMessage = "Invalid argument: ${error.message}";
    } else {
      errorMessage = AppStrings.unknownError.tr;
    }
    print('*****************************************');
    Helpers.showSnackBar(errorMessage);
  }

  /// Logs error to Firebase Crashlytics
  static void _logToCrashlytics(dynamic error, StackTrace? stackTrace) {
    try {
      // Record error to Crashlytics
      FirebaseCrashlytics.instance.recordError(
        error,
        stackTrace ?? StackTrace.current,
        reason: 'Error caught by ErrorHandler',
        fatal: false,
      );

      // Add custom keys for better debugging
      if (error is DioException) {
        FirebaseCrashlytics.instance.setCustomKey('error_type', 'DioException');
        FirebaseCrashlytics.instance.setCustomKey(
          'dio_error_type',
          error.type.toString(),
        );
        if (error.response != null) {
          FirebaseCrashlytics.instance.setCustomKey(
            'status_code',
            error.response?.statusCode ?? 0,
          );
          FirebaseCrashlytics.instance.setCustomKey(
            'endpoint',
            error.requestOptions.path,
          );
        }
      } else if (error is SocketException) {
        FirebaseCrashlytics.instance
            .setCustomKey('error_type', 'SocketException');
      } else {
        FirebaseCrashlytics.instance.setCustomKey(
          'error_type',
          error.runtimeType.toString(),
        );
      }
    } catch (e) {
      // Silently fail if Crashlytics logging fails
      log('Failed to log to Crashlytics: $e');
    }
  }

  static String _handleDioError(DioException error) {
    if (error.response != null) {
      final responseData = error.response?.data;
      log(responseData.toString());
      if (responseData is Map<String, dynamic>) {
        print('Dio Response ${jsonEncode(responseData)}');
        if (responseData.containsKey('message')) {
          return responseData['message'];
        } else if (responseData.containsKey('errors') &&
            responseData['errors'] is List) {
          List errors = responseData['errors'];
          return errors.map((e) => e['message']).join("\n");
        } else if (responseData.containsKey('error')) {
          return responseData['error']['message'] ??
              responseData['error'].toString();
        }
      }
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return AppStrings.timeoutError.tr;
      case DioExceptionType.cancel:
        return AppStrings.requestCancelled.tr;
      case DioExceptionType.badResponse:
        return AppStrings.badResponseError.tr;
      case DioExceptionType.connectionError:
        return AppStrings.connectionError.tr;
      default:
        return AppStrings.someThingWentWrong.tr;
    }
  }
}

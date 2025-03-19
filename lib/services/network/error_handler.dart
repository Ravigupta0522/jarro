// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:vfoods/core/helpers/exports.dart'; // Required for kIsWeb

class ErrorHandler {
  static void handleError(dynamic error) {
    Helpers.dismissLoadingWidget();
    String errorMessage = AppStrings.someThingWentWrong;
    print('*****************************************');
    print('❌Error Handler $error');

    if (error is DioException) {
      errorMessage = _handleDioError(error);
    } else if (!kIsWeb && error is SocketException) {
      errorMessage = AppStrings.noInternetError;
    } else if (error is PlatformException) {
      errorMessage = error.message ?? AppStrings.someThingWentWrong;
    } else if (error is MissingPluginException) {
      errorMessage = AppStrings.pluginMissingError;
    } else if (error is FormatException) {
      errorMessage = AppStrings.invalidFormatError;
    } else if (error is AssertionError) {
      errorMessage = "Assertion failed: ${error.message}";
    } else if (error is TypeError) {
      errorMessage = AppStrings.typeMismatchError;
    } else if (error is ArgumentError) {
      errorMessage = "Invalid argument: ${error.message}";
    } else {
      errorMessage = AppStrings.unknownError;
    }
    print('*****************************************');
    Helpers.showSnackBar(errorMessage);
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
        return AppStrings.timeoutError;
      case DioExceptionType.cancel:
        return AppStrings.requestCancelled;
      case DioExceptionType.badResponse:
        return AppStrings.badResponseError;
      case DioExceptionType.connectionError:
        return AppStrings.connectionError;
      default:
        return AppStrings.someThingWentWrong;
    }
  }
}

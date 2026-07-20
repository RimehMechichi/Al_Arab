import 'package:flutter/material.dart';
import '../../shared/widgets/shared_widgets.dart';
import 'app_exceptions.dart';

class AppErrorHandler {
  static void handleError(
    BuildContext context,
    AppException exception, {
    VoidCallback? onRetry,
  }) {
    // Log error here
    debugPrint('Error: ${exception.runtimeType} - ${exception.message}');

    String message = exception.message;

    // User-friendly messages
    if (exception is NoInternetConnectionException) {
      message = 'لا يوجد اتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';
    } else if (exception is TimeoutException) {
      message = 'انتهت مهلة الطلب. يرجى المحاولة مرة أخرى.';
    } else if (exception is UnauthorizedException) {
      message = 'جلسة غير صالحة. يرجى تسجيل الدخول مرة أخرى.';
    } else if (exception is ServerException) {
      message = 'حدث خطأ في الخادم. يرجى المحاولة لاحقاً.';
    } else if (exception is CacheException) {
      message = 'حدث خطأ في تحميل البيانات المخزنة.';
    } else if (exception is DatabaseException) {
      message = 'حدث خطأ في قاعدة البيانات.';
    }

    AppDialogs.showErrorDialog(context, message: message, onRetry: onRetry);
  }

  static String getErrorMessage(dynamic error) {
    if (error is AppException) {
      if (error is NoInternetConnectionException) {
        return 'لا يوجد اتصال بالإنترنت';
      } else if (error is TimeoutException) {
        return 'انتهت مهلة الطلب';
      } else if (error is UnauthorizedException) {
        return 'جلسة غير صالحة';
      } else if (error is ServerException) {
        return 'خطأ في الخادم';
      }
      return error.message;
    }
    return 'حدث خطأ غير متوقع';
  }
}

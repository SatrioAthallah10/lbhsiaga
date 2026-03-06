import 'package:dio/dio.dart';
import 'package:driver_delivery_app/core/network/auth_interceptor.dart';
import 'package:driver_delivery_app/core/network/network_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

String _redactSensitiveLogs(String input) {
  var output = input;

  output = output.replaceAllMapped(
    RegExp(
      r'(Authorization:\s*Bearer\s+)([^\s,]+)',
      caseSensitive: false,
    ),
    (match) => '${match.group(1)}<redacted>',
  );

  output = output.replaceAllMapped(
    RegExp(r'("token"\s*:\s*")([^"]+)(")', caseSensitive: false),
    (match) => '${match.group(1)}<redacted>${match.group(3)}',
  );

  output = output.replaceAllMapped(
    RegExp(r'("password"\s*:\s*")([^"]+)(")', caseSensitive: false),
    (match) => '${match.group(1)}<redacted>${match.group(3)}',
  );

  return output;
}

void _safeLogPrint(Object object) {
  debugPrint(_redactSensitiveLogs(object.toString()));
}

final dioClientProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: NetworkConfig.baseUrl,
    connectTimeout: NetworkConfig.connectTimeout,
    receiveTimeout: NetworkConfig.receiveTimeout,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  dio.interceptors.add(AuthInterceptor(ref));
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: true,
        responseHeader: true,
        requestBody: true,
        responseBody: true,
        error: true,
        logPrint: _safeLogPrint,
      ),
    );
  }

  return dio;
});

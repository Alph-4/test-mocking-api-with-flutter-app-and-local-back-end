import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/core/config/app_config.dart';
import 'package:todo_app/core/config/app_environment.dart';

/// Client HTTP configuré dynamiquement selon l'environnement courant.
///
/// Lorsque l'environnement change, une nouvelle instance de Dio est créée
/// avec la nouvelle `baseUrl`, permettant le switch Dev/Prod à chaud.
class DioClient {
  DioClient._();

  static Dio create(AppEnvironment environment) {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl(environment),
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    dio.interceptors.add(
      LogInterceptor(
        responseBody: true,
        error: true,
        logPrint: (obj) => debugPrint('[DIO] $obj'),
      ),
    );
    return dio;
  }
}

/// Provider qui expose une instance de Dio selon l'environnement courant.
final dioClientProvider = Provider.family<Dio, AppEnvironment>((
  ref,
  environment,
) {
  return DioClient.create(environment);
});

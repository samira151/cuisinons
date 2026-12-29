import 'package:dio/dio.dart';

import '../exceptions/api_exception.dart';
import '../models/category_model.dart';
import '../models/meal_model.dart';
import '../models/meal_summary_model.dart';

/// Source de données distante interrogeant l'API gratuite TheMealDB (clé de test `1`).
class MealDbRemoteDataSource {
  MealDbRemoteDataSource({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1/';

  final Dio _dio;

  Future<List<CategoryModel>> fetchCategories() async {
    final data = await _getJson('categories.php');
    final rawList = data['categories'];
    if (rawList is! List) {
      return const [];
    }
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(CategoryModel.fromJson)
        .where((cat) => cat.name.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<MealSummaryModel>> fetchMealsByCategory(String category) async {
    final data = await _getJson(
      'filter.php',
      queryParameters: {'c': category},
    );
    final rawList = data['meals'];
    if (rawList is! List) {
      return const [];
    }
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(MealSummaryModel.fromJson)
        .where((meal) => meal.id.isNotEmpty && meal.name.isNotEmpty)
        .toList(growable: false);
  }

  Future<MealModel> fetchMealById(String id) async {
    final data = await _getJson(
      'lookup.php',
      queryParameters: {'i': id},
    );
    final rawList = data['meals'];
    if (rawList is! List || rawList.isEmpty) {
      throw const ApiException('Recette introuvable.');
    }
    final first = rawList.first;
    if (first is! Map<String, dynamic>) {
      throw const ApiException('Format de recette invalide.');
    }
    return MealModel.fromJson(first);
  }

  Future<List<MealModel>> searchMealsByName(String query) async {
    final data = await _getJson(
      'search.php',
      queryParameters: {'s': query.trim()},
    );
    final rawList = data['meals'];
    if (rawList is! List) {
      return const [];
    }
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(MealModel.fromJson)
        .where((meal) => meal.id.isNotEmpty && meal.name.isNotEmpty)
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> _getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      final body = response.data;
      if (body == null) {
        throw const ApiException('Réponse vide du serveur.');
      }
      return body;
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      final message = switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout =>
          'Le serveur met trop de temps à répondre. Vérifiez votre connexion.',
        DioExceptionType.connectionError =>
          'Impossible de contacter TheMealDB. Vérifiez votre connexion Internet.',
        _ => statusCode != null
            ? 'Erreur du serveur (code $statusCode).'
            : 'Une erreur réseau est survenue.',
      };
      throw ApiException(message, statusCode: statusCode);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Impossible de lire les données de la recette.');
    }
  }
}

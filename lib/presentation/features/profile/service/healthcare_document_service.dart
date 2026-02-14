import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:doctor_app/core/constants/sharedPref.dart';
import '../models/healthcare_document_model.dart';
import '../../../../core/constants/dio_client.dart';

class HealthcareDocumentService {
  final Dio _dio = DioClient().dio;

  // GET - Get document by userId
  Future<HealthcareDocumentModel?> getHealthcareDocument() async {
    try {
      // 🔑 Get current user ID
      final userId = await SharedPrefHelper.getUserId();
      if (userId == null || userId == 0) {
        print('❌ No user ID found, user is not logged in');
        return null;
      }

      print('📡 Fetching healthcare document for user ID: $userId');

      // TRY WITH USER ID FILTER FIRST
      try {
        final response = await _dio.get(
          "/MHealthcareDocument",
          queryParameters: {'userId': userId},
        );

        if (response.statusCode == 200) {
          if (response.data is List && (response.data as List).isNotEmpty) {
            // Handle array response
            for (var item in response.data) {
              final itemUserId = item['userId'] as int? ?? 0;
              if (itemUserId == userId) {
                return HealthcareDocumentModel.fromJson(item);
              }
            }
          } else if (response.data is Map<String, dynamic>) {
            // Handle single object response
            final data = response.data as Map<String, dynamic>;
            final documentUserId = data['userId'] as int? ?? 0;
            if (documentUserId == userId) {
              return HealthcareDocumentModel.fromJson(data);
            }
          }
        }
      } catch (e) {
        print('⚠️ Filtered query failed, trying without filter: $e');
      }

      // FALLBACK: Try without filter
      try {
        final response = await _dio.get("/MHealthcareDocument");

        if (response.statusCode == 200) {
          if (response.data is List && (response.data as List).isNotEmpty) {
            // Find document for current user in list
            for (var item in response.data) {
              final itemUserId = item['userId'] as int? ?? 0;
              if (itemUserId == userId) {
                return HealthcareDocumentModel.fromJson(item);
              }
            }
          } else if (response.data is Map<String, dynamic>) {
            final data = response.data as Map<String, dynamic>;
            final documentUserId = data['userId'] as int? ?? 0;
            if (documentUserId == userId) {
              return HealthcareDocumentModel.fromJson(data);
            }
          }
        }
      } catch (e) {
        print('⚠️ Fallback query also failed: $e');
      }

      print('📭 No document found for current user ID: $userId');
      return null;
    } on DioException catch (e) {
      // Handle 404 specifically - it means no document exists
      if (e.response?.statusCode == 404) {
        print('📭 No healthcare document found (404) - Returning null');
        return null;
      }

      print('❌ Dio error in getHealthcareDocument: ${e.message}');
      print('❌ Status: ${e.response?.statusCode}');
      print('❌ Data: ${e.response?.data}');

      rethrow;
    } catch (e) {
      print('❌ Unexpected error in getHealthcareDocument: $e');
      rethrow;
    }
  }

  // GET - Get document by ID
  Future<HealthcareDocumentModel?> getHealthcareDocumentById(int id) async {
    try {
      final response = await _dio.get("/MHealthcareDocument/$id");

      if (response.statusCode == 200) {
        return HealthcareDocumentModel.fromJson(response.data);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      throw Exception(e.message ?? "Failed to load healthcare document by ID");
    }
  }

  // Add this method to debug API response
  Future<void> debugApiResponse() async {
    try {
      print('🔍 Debugging API response...');
      final response = await _dio.get("/MHealthcareDocument");

      print('✅ Status: ${response.statusCode}');
      print('✅ Type: ${response.data.runtimeType}');
      print('✅ Data: ${response.data}');

      // Check if it's a Map
      if (response.data is Map<String, dynamic>) {
        print('✅ API returns: SINGLE OBJECT (Map)');
        print('✅ Keys: ${(response.data as Map).keys.toList()}');
      }
      // Check if it's a List
      else if (response.data is List) {
        print('✅ API returns: LIST (Array)');
        print('✅ Length: ${(response.data as List).length}');
      }
      // Check if it's a String
      else if (response.data is String) {
        print('✅ API returns: STRING (might be JSON)');
      } else {
        print('❓ Unknown type: ${response.data.runtimeType}');
      }
    } catch (e) {
      print('❌ Debug error: $e');
    }
  }

  // POST - Create document
  Future<HealthcareDocumentModel> createHealthcareDocument(
    HealthcareDocumentModel document,
  ) async {
    try {
      // Get user ID to ensure we're creating for the right user
      final userId = await SharedPrefHelper.getUserId();
      if (userId == null || userId == 0) {
        throw Exception('User not logged in');
      }

      // Ensure document has correct user ID
      final documentToSend = document.copyWith(userId: userId);

      final response = await _dio.post(
        "/MHealthcareDocument/create",
        data: documentToSend.toJson(),
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        return HealthcareDocumentModel.fromJson(response.data);
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } on DioException catch (e) {
      throw Exception(e.message ?? "Failed to create healthcare document");
    }
  }

  // POST - Update document
  Future<bool> updateHealthcareDocument(
    int id,
    HealthcareDocumentModel document,
  ) async {
    try {
      final response = await _dio.post(
        "/MHealthcareDocument/update/$id",
        data: document.toJson(),
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } on DioException catch (e) {
      throw Exception(e.message ?? "Failed to update healthcare document");
    }
  }

  Future<bool> hasUserSubmittedDocuments() async {
    try {
      final document = await getHealthcareDocument();
      return document != null && document.id > 0;
    } catch (e) {
      print('❌ Error checking documents: $e');
      return false;
    }
  }
}

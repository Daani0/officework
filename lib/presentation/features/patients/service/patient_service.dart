// lib/data/services/patient_service.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../../../../core/constants/dio_client.dart';
import '../../../../core/providers/network_provider.dart';
import '../models/patient_model.dart';

class PatientService {
  final DioClient _dioClient;

  PatientService(this._dioClient);

  Future<ApiResponse<List<UserHealthcareMappingModel>>>
      getPatientsByHealthcareId(int healthcareId) async {
    try {
      final response = await _dioClient.get(
        '/MUserHealthcareMapping/by-healthcare/$healthcareId',
      );

      if (response.statusCode == 200 && response.data is List) {
        final patients = (response.data as List)
            .map((e) => UserHealthcareMappingModel.fromJson(e))
            .toList();

        return ApiResponse(
          success: true,
          data: patients,
          message: 'Patients fetched successfully',
        );
      }

      return ApiResponse(
        success: false,
        message: 'Invalid server response',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: _handleDioError(e),
      );
    }
  }

  Future<ApiResponse<UserHealthcareMappingModel>> getPatientByUserId(
    int userId,
  ) async {
    try {
      final response = await _dioClient.get(
        '/MUserHealthcareMapping/by-user/$userId',
      );

      if (response.statusCode == 200) {
        // If response is a list, take the first item
        final data = response.data is List
            ? (response.data as List).first
            : response.data;

        final patient = UserHealthcareMappingModel.fromJson(data);
        return ApiResponse(
          success: true,
          data: patient,
          message: 'Patient fetched successfully',
        );
      } else {
        return ApiResponse(
          success: false,
          message: 'Failed to fetch patient',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: _handleDioError(e),
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  // Get patients by clinic ID
  Future<ApiResponse<List<UserHealthcareMappingModel>>> getPatientsByClinicId(
    int clinicId,
  ) async {
    try {
      final response = await _dioClient.get(
        '/MUserHealthcareMapping/by-clinic/$clinicId',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data as List<dynamic>;
        final patients = data
            .map((json) => UserHealthcareMappingModel.fromJson(json))
            .toList();

        return ApiResponse(
          success: true,
          data: patients,
          message: 'Patients fetched successfully',
        );
      } else {
        return ApiResponse(
          success: false,
          message: 'Failed to fetch patients',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: _handleDioError(e),
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  Future<ApiResponse<int>> createPatientMapping(
    UserHealthcareMappingModel model,
  ) async {
    try {
      final response = await _dioClient.post(
        '/MUserHealthcareMapping',
        data: model.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        int? id;

        if (data is int) {
          id = data;
        } else if (data is Map && data['id'] != null) {
          id = data['id'];
        } else if (data is Map && data['data'] != null) {
          id = data['data'];
        }

        return ApiResponse(
          success: id != null,
          data: id,
          message: id != null
              ? 'Patient mapping created successfully'
              : 'Patient created but ID not returned',
        );
      }

      return ApiResponse(
        success: false,
        message: 'Failed to create patient mapping',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: _handleDioError(e),
      );
    }
  }

  // Update patient mapping
  Future<ApiResponse<bool>> updatePatientMapping(
    UserHealthcareMappingModel model,
  ) async {
    try {
      final response = await _dioClient.put(
        '/MUserHealthcareMapping/${model.id}',
        data: model.toJson(),
      );

      if (response.statusCode == 200) {
        return ApiResponse(
          success: true,
          data: true,
          message: 'Patient mapping updated successfully',
        );
      } else {
        return ApiResponse(
          success: false,
          data: false,
          message: 'Failed to update patient mapping',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        data: false,
        message: _handleDioError(e),
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        data: false,
        message: 'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  // Delete patient mapping (soft delete)
  Future<ApiResponse<bool>> deletePatientMapping(int id) async {
    try {
      final response = await _dioClient.delete(
        '/MUserHealthcareMapping/$id',
      );

      if (response.statusCode == 200) {
        return ApiResponse(
          success: true,
          data: true,
          message: 'Patient mapping deleted successfully',
        );
      } else {
        return ApiResponse(
          success: false,
          data: false,
          message: 'Failed to delete patient mapping',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        data: false,
        message: _handleDioError(e),
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        data: false,
        message: 'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  // Error handler for DioException
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Send timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout. The server is taking too long to respond.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['message'];
        if (statusCode == 400) {
          return message ?? 'Bad request. Please check your input.';
        } else if (statusCode == 401) {
          return 'Unauthorized. Please login again.';
        } else if (statusCode == 403) {
          return 'Forbidden. You don\'t have permission to access this resource.';
        } else if (statusCode == 404) {
          return message ?? 'Resource not found.';
        } else if (statusCode == 500) {
          return 'Server error. Please try again later.';
        }
        return message ?? 'Server error occurred (${statusCode ?? 'unknown'})';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.badCertificate:
        return 'SSL certificate error.';
      case DioExceptionType.connectionError:
        return 'Connection error. Please check your internet connection.';
      default:
        return error.message ?? 'An unknown error occurred.';
    }
  }
}

final patientServiceProvider = Provider<PatientService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return PatientService(dioClient);
});

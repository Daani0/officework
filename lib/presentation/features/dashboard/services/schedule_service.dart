// lib/presentation/features/schedule/service/schedule_service.dart

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/dio_client.dart';
import '../../../../core/providers/network_provider.dart';
import '../models/healthcare_schedule.dart';

class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
  });
}

class ScheduleService {
  final DioClient _dioClient;

  ScheduleService(this._dioClient);
// Add these methods to ScheduleService class

// Fix schedule with wrong healthcare professional ID
  Future<ApiResponse<bool>> fixScheduleHealthcareId(
    int scheduleId,
    int correctHealthcareId,
  ) async {
    try {
      debugPrint(
          '🔧 Attempting to fix schedule $scheduleId to healthcare ID $correctHealthcareId');

      // First get the schedule
      final getResponse = await getScheduleById(scheduleId);

      if (!getResponse.success || getResponse.data == null) {
        return ApiResponse(
          success: false,
          message: 'Failed to fetch schedule for update',
        );
      }

      final currentSchedule = getResponse.data!;

      debugPrint(
          '📋 Current schedule healthcare ID: ${currentSchedule.healthcareProfessionalProfileId}');

      // Create updated schedule with correct healthcare ID
      final updatedSchedule = currentSchedule.copyWith(
        healthcareProfessionalProfileId: correctHealthcareId,
      );

      debugPrint(
          '🔧 Updating schedule with healthcare ID: ${updatedSchedule.healthcareProfessionalProfileId}');

      // Update the schedule
      final updateResponse = await updateSchedule(scheduleId, updatedSchedule);

      if (updateResponse.success) {
        debugPrint('✅ Successfully fixed schedule $scheduleId');
      } else {
        debugPrint('❌ Failed to fix schedule: ${updateResponse.message}');
      }

      return updateResponse;
    } catch (e, stackTrace) {
      debugPrint('❌ Error fixing schedule: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse(
        success: false,
        message: 'Error fixing schedule: ${e.toString()}',
      );
    }
  }

// Get schedules by healthcare professional ID
  Future<ApiResponse<List<HealthcareProScheduleModel>>>
      getSchedulesByHealthcareId(
    int healthcareId,
  ) async {
    try {
      final response = await getAllSchedules();

      if (!response.success || response.data == null) {
        return response;
      }

      final filteredSchedules = response.data!
          .where((s) => s.healthcareProfessionalProfileId == healthcareId)
          .toList();

      debugPrint(
          '📅 Filtered ${filteredSchedules.length} schedules for healthcare ID $healthcareId');

      return ApiResponse(
        success: true,
        data: filteredSchedules,
        message: 'Schedules filtered successfully',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Error filtering schedules: ${e.toString()}',
      );
    }
  }

  Future<ApiResponse<List<HealthcareProScheduleModel>>>
      getAllSchedules() async {
    try {
      final response = await _dioClient.get(
        ApiConstants.healthcareProSchedule,
      );

      debugPrint('📅 Schedule API Response: ${response.statusCode}');
      debugPrint('📅 Schedule Data: ${response.data}');

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> dataList =
            response.data is List ? response.data : [response.data];

        final schedules = dataList
            .map((json) => HealthcareProScheduleModel.fromJson(json))
            .toList();

        debugPrint('✅ Parsed ${schedules.length} schedules');

        return ApiResponse(
          success: true,
          data: schedules,
          message: 'Schedules fetched successfully',
        );
      }

      return ApiResponse(
        success: false,
        message: response.data?['message'] ?? 'Failed to fetch schedules',
      );
    } on DioException catch (e) {
      debugPrint('❌ Schedule fetch DioException: ${e.message}');
      debugPrint('❌ Response: ${e.response?.data}');
      return ApiResponse(
        success: false,
        message: _handleDioError(e),
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Schedule fetch error: $e');
      debugPrint('Stack trace: $stackTrace');
      return ApiResponse(
        success: false,
        message: 'Error fetching schedules: ${e.toString()}',
      );
    }
  }

  // Get schedule by ID
  Future<ApiResponse<HealthcareProScheduleModel>> getScheduleById(
      int id) async {
    try {
      final response = await _dioClient.get(
        '${ApiConstants.healthcareProSchedule}/$id',
      );

      if (response.statusCode == 200 && response.data != null) {
        final schedule = HealthcareProScheduleModel.fromJson(response.data);

        return ApiResponse(
          success: true,
          data: schedule,
          message: 'Schedule fetched successfully',
        );
      }

      return ApiResponse(
        success: false,
        message: response.data?['message'] ?? 'Schedule not found',
      );
    } on DioException catch (e) {
      debugPrint('❌ Schedule fetch by ID DioException: ${e.message}');
      return ApiResponse(
        success: false,
        message: _handleDioError(e),
      );
    } catch (e) {
      debugPrint('❌ Schedule fetch by ID error: $e');
      return ApiResponse(
        success: false,
        message: 'Error fetching schedule: ${e.toString()}',
      );
    }
  }

  // Create schedule
  Future<ApiResponse<HealthcareProScheduleModel>> createSchedule(
    HealthcareProScheduleModel schedule,
  ) async {
    try {
      final response = await _dioClient.post(
        '${ApiConstants.healthcareProSchedule}/create',
        data: schedule.toJson(),
      );

      if (response.statusCode == 200 && response.data != null) {
        final createdSchedule =
            HealthcareProScheduleModel.fromJson(response.data);

        return ApiResponse(
          success: true,
          data: createdSchedule,
          message: 'Schedule created successfully',
        );
      }

      return ApiResponse(
        success: false,
        message: response.data?['message'] ?? 'Failed to create schedule',
      );
    } on DioException catch (e) {
      debugPrint('❌ Schedule create DioException: ${e.message}');
      return ApiResponse(
        success: false,
        message: _handleDioError(e),
      );
    } catch (e) {
      debugPrint('❌ Schedule create error: $e');
      return ApiResponse(
        success: false,
        message: 'Error creating schedule: ${e.toString()}',
      );
    }
  }

  // Update schedule
  Future<ApiResponse<bool>> updateSchedule(
    int id,
    HealthcareProScheduleModel schedule,
  ) async {
    try {
      final response = await _dioClient.post(
        '${ApiConstants.healthcareProSchedule}/update/$id',
        data: schedule.toJson(),
      );

      if (response.statusCode == 200) {
        return ApiResponse(
          success: true,
          data: true,
          message: 'Schedule updated successfully',
        );
      }

      return ApiResponse(
        success: false,
        message: response.data?['message'] ?? 'Failed to update schedule',
      );
    } on DioException catch (e) {
      debugPrint('❌ Schedule update DioException: ${e.message}');
      return ApiResponse(
        success: false,
        message: _handleDioError(e),
      );
    } catch (e) {
      debugPrint('❌ Schedule update error: $e');
      return ApiResponse(
        success: false,
        message: 'Error updating schedule: ${e.toString()}',
      );
    }
  }

  // Delete schedule (soft delete)
  Future<ApiResponse<bool>> deleteSchedule(int id) async {
    try {
      final response = await _dioClient.post(
        '${ApiConstants.healthcareProSchedule}/delete/$id',
      );

      if (response.statusCode == 200) {
        return ApiResponse(
          success: true,
          data: true,
          message: 'Schedule deleted successfully',
        );
      }

      return ApiResponse(
        success: false,
        message: response.data?['message'] ?? 'Failed to delete schedule',
      );
    } on DioException catch (e) {
      debugPrint('❌ Schedule delete DioException: ${e.message}');
      return ApiResponse(
        success: false,
        message: _handleDioError(e),
      );
    } catch (e) {
      debugPrint('❌ Schedule delete error: $e');
      return ApiResponse(
        success: false,
        message: 'Error deleting schedule: ${e.toString()}',
      );
    }
  }

  // Helper method to handle Dio errors
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Send timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Receive timeout. Please try again.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401) {
          return 'Unauthorized. Please login again.';
        } else if (statusCode == 404) {
          return 'Resource not found.';
        } else if (statusCode == 500) {
          return 'Server error. Please try again later.';
        }
        return error.response?.data?['message'] ??
            'Request failed with status: $statusCode';
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      default:
        return 'An unexpected error occurred: ${error.message}';
    }
  }
}

final scheduleServiceProvider = Provider<ScheduleService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ScheduleService(dioClient);
});

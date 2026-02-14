import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/healthcare_document_model.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../service/healthcare_document_service.dart';

// Service Provider
final healthcareDocumentServiceProvider =
    Provider<HealthcareDocumentService>((ref) {
  return HealthcareDocumentService();
});

// Controller Provider
final healthcareDocumentControllerProvider = StateNotifierProvider<
    HealthcareDocumentController, AsyncValue<HealthcareDocumentModel?>>(
  (ref) =>
      HealthcareDocumentController(ref.read(healthcareDocumentServiceProvider)),
);

// StateNotifier Controller
class HealthcareDocumentController
    extends StateNotifier<AsyncValue<HealthcareDocumentModel?>> {
  final HealthcareDocumentService _service;

  HealthcareDocumentController(this._service)
      : super(const AsyncValue.data(null)) {
    loadHealthcareDocument();
  }

  // Load existing data
  Future<void> loadHealthcareDocument() async {
    try {
      state = const AsyncValue.loading();
      final document = await _service.getHealthcareDocument();
      state = AsyncValue.data(document);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // Create new document
  Future<void> createHealthcareDocument(
      HealthcareDocumentModel document) async {
    try {
      state = const AsyncValue.loading();
      final createdDocument = await _service.createHealthcareDocument(document);
      state = AsyncValue.data(createdDocument);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  // Update existing document
  Future<void> updateHealthcareDocument(
      int id, HealthcareDocumentModel document) async {
    try {
      state = const AsyncValue.loading();
      final success = await _service.updateHealthcareDocument(id, document);
      if (success) {
        state = AsyncValue.data(document);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  // Refresh data
  void refresh() {
    loadHealthcareDocument();
  }
}

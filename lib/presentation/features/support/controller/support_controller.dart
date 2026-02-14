import 'package:doctor_app/core/providers/network_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/support_model.dart';
import '../services/support_service.dart';

final supportServiceProvider = Provider<SupportService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return SupportService(dioClient);
});

final supportControllerProvider =
    StateNotifierProvider<SupportController, AsyncValue<ContactFormModel?>>(
  (ref) {
    final service = ref.watch(supportServiceProvider);
    return SupportController(service);
  },
);

class SupportController extends StateNotifier<AsyncValue<ContactFormModel?>> {
  final SupportService _service;

  SupportController(this._service) : super(const AsyncValue.data(null));

  Future<void> submitForm(ContactFormModel form) async {
    state = const AsyncValue.loading();
    try {
      debugPrint("Contact form payload: ${form.toJson()}");
      final result = await _service.submitContactForm(form);
      state = AsyncValue.data(result);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

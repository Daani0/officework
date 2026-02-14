import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../presentation/features/auth/service/auth_service.dart';
import 'network_provider.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return AuthService(dioClient);
});

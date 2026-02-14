import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../presentation/features/auth/service/auth_provider.dart';
import '../constants/dio_client.dart';
import '../widgets/service_manager.dart';

final dioClientProvider = Provider<DioClient>((ref) {
  return ServiceManager.dioClient;
});

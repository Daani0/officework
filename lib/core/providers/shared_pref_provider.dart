import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/sharedPref.dart';

// SharedPreferences Provider
final sharedPreferencesProvider =
    FutureProvider<SharedPreferences>((ref) async {
  await SharedPrefHelper.init();
  return await SharedPreferences.getInstance();
});

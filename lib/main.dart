import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sakeena/app.dart';
import 'package:sakeena/core/services/haptic_service.dart';
import 'package:sakeena/core/services/wakelock_service.dart';
import 'package:sakeena/data/local/local_storage_service.dart';
import 'package:sakeena/data/repositories/sakeena_repository.dart';
import 'package:sakeena/features/counter/counter_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final LocalStorageService storageService = LocalStorageService(prefs);
  final SakeenaRepository repository = LocalSakeenaRepository(storageService);

  final CounterController controller = CounterController(
    repository: repository,
    hapticService: const FlutterHapticService(),
    wakelockService: const FlutterWakelockService(),
  );

  runApp(SakeenaApp(controller: controller));
}

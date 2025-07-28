import 'package:get_it/get_it.dart';
import '../services/ad_service.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Services
  getIt.registerSingleton<AdService>(AdService());
  
  // Initialize services
  await getIt<AdService>().initialize();
}
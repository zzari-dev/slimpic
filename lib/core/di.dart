import 'package:get_it/get_it.dart';
import '../services/ad_service.dart';
import '../repositories/image_repository.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Repositories
  getIt.registerLazySingleton<ImageRepository>(() => ImageRepositoryImpl());
  
  // Services
  getIt.registerSingleton<AdService>(AdService());
  
  // Initialize services
  await getIt<AdService>().initialize();
}
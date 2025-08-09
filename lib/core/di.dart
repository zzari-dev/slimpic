import 'package:get_it/get_it.dart';
import '../services/ad_service.dart';
import '../repositories/image_repository.dart';
import '../providers/image_selection_provider.dart';
import '../providers/compression_provider.dart';
import '../providers/settings_provider.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Repositories
  getIt.registerLazySingleton<ImageRepository>(() => ImageRepositoryImpl());
  
  // Services
  getIt.registerSingleton<AdService>(AdService());
  
  // Providers
  getIt.registerFactory<ImageSelectionProvider>(() => ImageSelectionProvider(getIt<ImageRepository>()));
  getIt.registerFactory<CompressionProvider>(() => CompressionProvider(getIt<ImageRepository>()));
  getIt.registerFactory<SettingsProvider>(() => SettingsProvider());
  
  // Initialize services
  await getIt<AdService>().initialize();
}
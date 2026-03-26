import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'cubits/home_cubit.dart';
import 'cubits/wishlist/wishlist_cubit.dart';
import 'cubits/auth/auth_cubit.dart';
import 'cubits/chat/chat_cubit.dart';
import 'cubits/chat/message_cubit.dart';
import 'cubits/profile/profile_cubit.dart';
import 'cubits/local/local_cubit.dart';
import 'data/repositories/category_repository.dart';
import 'data/repositories/product_repository.dart';
import 'data/repositories/product_image_repository.dart';
import 'data/repositories/user_repository.dart';
import 'data/repositories/favorite_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/chat_repository.dart';
import 'data/repositories/message_repository.dart';
import 'data/repositories/location_repository.dart';
import 'cubits/publications/publication_cubit.dart';
import 'services/sync_service.dart';
import 'services/connectivity_service.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'src/generated/l10n/app_localizations.dart';
import 'screens/session_manager.dart';
import 'app_entry_point.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';

final GetIt getIt = GetIt.instance;

void setupServiceLocator() {
  // =====================
  // Core Services
  // =====================
  getIt.registerLazySingleton<ConnectivityService>(() => ConnectivityService());

  // =====================
  // Repositories (Offline-First)
  // =====================
  getIt.registerLazySingleton<CategoryRepository>(() => CategoryRepository());
  getIt.registerLazySingleton<UserRepository>(() => UserRepository());
  getIt.registerLazySingleton<ProductRepository>(() => ProductRepository());
  getIt.registerLazySingleton<ProductImageRepository>(
    () => ProductImageRepository(),
  );
  getIt.registerLazySingleton<LocationRepository>(() => LocationRepository());
  getIt.registerLazySingleton<FavoriteRepository>(() => FavoriteRepository());
  getIt.registerLazySingleton<ChatRepository>(() => ChatRepository());
  getIt.registerLazySingleton<MessageRepository>(() => MessageRepository());

  // Auth Repository (API-based)
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepository());

  // =====================
  // Sync Service
  // =====================
  getIt.registerLazySingleton<SyncService>(
    () => SyncService(
      connectivityService: getIt<ConnectivityService>(),
      productRepository: getIt<ProductRepository>(),
      categoryRepository: getIt<CategoryRepository>(),
      userRepository: getIt<UserRepository>(),
      favoriteRepository: getIt<FavoriteRepository>(),
      chatRepository: getIt<ChatRepository>(),
      messageRepository: getIt<MessageRepository>(),
    ),
  );
}

Future<void> main() async {
  // Ensure Flutter widgets are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SessionManager
  final sessionManager = await SessionManager.getInstance();
  getIt.registerSingleton<SessionManager>(sessionManager);

  // Setup service locator for repositories and services
  setupServiceLocator();

  // Initialize UserRepository to load auth token from SharedPreferences
  final userRepository = getIt<UserRepository>();
  await userRepository.initialize();
  debugPrint('✅ UserRepository initialized - token loaded from SharedPreferences');

  // Initialize sync service
  final syncService = getIt<SyncService>();
  await syncService.initialize();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize FCM Service (only permissions, token will be sent after login)
  final fcmService = FirebaseMessagingService();
  await fcmService.initialize();

  runApp(const DelallaMarketplaceApp());
}

class DelallaMarketplaceApp extends StatelessWidget {
  const DelallaMarketplaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => LocaleCubit()),
        BlocProvider(create: (context) => HomeCubit()),
        BlocProvider(create: (context) => WishlistCubit()),
        BlocProvider(create: (context) => ChatCubit()),
        BlocProvider(create: (context) => MessageCubit()),

        BlocProvider(
          create: (context) => ProfileCubit(
            userRepository: getIt<UserRepository>(),
            homeCubit: context.read<HomeCubit>(),
            productRepository: getIt<ProductRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => PublishCubit(
            productRepository: getIt<ProductRepository>(),
            categoryRepository: getIt<CategoryRepository>(),
            locationRepository: getIt<LocationRepository>(),
          ),
        ),
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(
            authRepository: getIt<AuthRepository>(),
            sessionManager: getIt<SessionManager>(),
          ),
        ),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Delalla Marketplace',
            locale: locale,
            theme: ThemeData(
              primaryColor: const Color(0xFFFFC107),
              scaffoldBackgroundColor: const Color(0xFFF5F5F5),
              useMaterial3: true,
            ),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) {
              final currentLocale = Localizations.localeOf(context);
              return Directionality(
                textDirection: currentLocale.languageCode == 'ar'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: child!,
              );
            },
            home: const AppEntryPoint(),
          );
        },
      ),
    );
  }
}

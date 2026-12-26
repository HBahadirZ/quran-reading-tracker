import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseInitialized = false;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseInitialized = true;
    debugPrint('Firebase initialized successfully');
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  runApp(
    ProviderScope(
      child: KuranTakipApp(firebaseReady: firebaseInitialized),
    ),
  );
}

/// App root widget. Using ConsumerStatefulWidget reduces Flutter web
/// widget inspector issues with Ref (LegacyJavaScriptObject error).
class KuranTakipApp extends ConsumerStatefulWidget {
  final bool firebaseReady;

  const KuranTakipApp({super.key, this.firebaseReady = false});

  @override
  ConsumerState<KuranTakipApp> createState() => _KuranTakipAppState();
}

class _KuranTakipAppState extends ConsumerState<KuranTakipApp> {
  @override
  Widget build(BuildContext context) {
    if (!widget.firebaseReady) {
      return MaterialApp(
        title: 'Holy Quran',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Failed to start application',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text('Could not connect to Firebase'),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    // Refresh page
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Holy Quran',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}

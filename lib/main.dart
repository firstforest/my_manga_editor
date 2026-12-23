import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_manga_editor/theme/app_theme.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:my_manga_editor/env_config.dart';
import 'package:my_manga_editor/feature/app_notice/view/app_notice_banner.dart';
import 'package:my_manga_editor/router.dart';
import 'package:my_manga_editor_data/service/firebase/auth_service.dart';
import 'package:my_manga_editor_data/service/firebase/firebase_config.dart';

Future<void> main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  final env = EnvConfig.current;

  if (kIsWeb && env.enableSemanticsOnStart) {
    SemanticsBinding.instance.ensureSemantics();
  }

  // Initialize Firebase with environment-specific options
  await initializeFirebase(options: env.firebaseOptions);

  runApp(ScreenUtilInit(
    child: ProviderScope(
      overrides: [
        webClientIdProvider.overrideWithValue(env.webClientId),
      ],
      child: const MyApp(),
    ),
  ));
}

// テーマは context に依存しないので、ビルドのたびに作り直さず一度だけ作る
final _appTheme = buildAppTheme();

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: '漫画プロットエディタ Komakusa',
      theme: _appTheme,
      localizationsDelegates: FlutterQuillLocalizations.localizationsDelegates,
      routerConfig: router,
      // お知らせバナーは画面を問わず出したいので、router の外側で重ねる
      builder: (context, child) =>
          AppNoticeScope(child: child ?? const SizedBox.shrink()),
    );
  }
}

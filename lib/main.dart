import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:project_x/controller/app_controller.dart';
import 'package:project_x/l10n/app_localizations.dart';
import 'package:project_x/utils/app_color.dart';
import 'package:project_x/utils/app_responsive.dart';
import 'package:project_x/view/splash/splash_view.dart';

// import 'package:project_x/view/widgets/transitions/widget_no_transition.dart';

void main() async {
  await AppController.instance.initAppConfigs();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void dispose() {
    AppController.instance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Project X',
      theme: ThemeData(
        fontFamily: 'Mulish',
        useMaterial3: true,
        pageTransitionsTheme: PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          },
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: AppColor.colorFieldBackground,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      scrollBehavior: AppResponsive.instance.setGestures(),
      builder: (context, child) {
        AppController.instance.changeDeviceSize();
        final mediaQueryData = MediaQuery.of(context);
        final scale = mediaQueryData.textScaler.clamp(
          minScaleFactor: 1.0,
          maxScaleFactor: 1.0,
        );
        return MediaQuery(
          key: UniqueKey(),
          data: mediaQueryData.copyWith(textScaler: scale),
          child: child!,
        );
      },
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Keep the legacy language until all existing screens are translated.
      locale: const Locale('pt', 'BR'),
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: SplashView(),
    );
  }
}

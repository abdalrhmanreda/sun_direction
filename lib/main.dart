import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:sun_direction/features/sun_compass/sun_compass_controller.dart';
import 'package:sun_direction/features/sun_compass/sun_compass_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // System chrome: edge-to-edge dark mode
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF060D1A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const SunDirectionApp());
}

class SunDirectionApp extends StatelessWidget {
  const SunDirectionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SunCompassController(),
      child: MaterialApp(
        title: 'Sun Direction',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.dark(
            primary: const Color(0xFFFFD700),
            surface: const Color(0xFF0A1628),
          ),
          scaffoldBackgroundColor: const Color(0xFF060D1A),
          fontFamily: 'SF Pro Display',
          useMaterial3: true,
        ),
        home: const SunCompassScreen(),
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'theme/app_colors.dart' as colors;
import 'screens/login/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/cashback/cashback_screen.dart';
import 'screens/location/location_screen.dart';
import 'screens/donation/donation_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'services/notification_service.dart';

class SolidariApp extends StatefulWidget {
  const SolidariApp({super.key});

  @override
  State<SolidariApp> createState() => _SolidariAppState();
}

class _SolidariAppState extends State<SolidariApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<AppNotification>? _notifSub;

  @override
  void initState() {
    super.initState();
    _notifSub = NotificationService.stream.listen(_onNotification);
  }

  @override
  void dispose() {
    _notifSub?.cancel();
    super.dispose();
  }

  void _onNotification(AppNotification notif) {
    _messengerKey.currentState
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          duration: const Duration(seconds: 4),
          content: _NotificationBanner(notification: notif),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Solidari',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      initialRoute: '/cashback',
      routes: {
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const HomeScreen(),
        '/cashback': (_) => const CashbackScreen(),
        '/location': (_) => const LocationScreen(),
        '/donation': (_) => const DonationScreen(),
        '/profile': (_) => const ProfileScreen(),
      },
    );
  }
}

class _NotificationBanner extends StatelessWidget {
  const _NotificationBanner({required this.notification});
  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [colors.greenDark, colors.greenAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colors.greenDark.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            notification.emoji,
            style: const TextStyle(fontSize: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  notification.title,
                  style: const TextStyle(
                    color: colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    fontFamily: 'Nunito',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  notification.body,
                  style: TextStyle(
                    color: colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                    fontFamily: 'Nunito',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

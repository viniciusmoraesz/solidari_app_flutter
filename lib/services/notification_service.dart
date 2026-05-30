import 'dart:async';

enum NotificationType {
  donationReceived,
  donationInTransit,
  donationDelivered,
  cashbackReceived,
  impactScoreUpdated,
}

class AppNotification {
  const AppNotification({
    required this.emoji,
    required this.title,
    required this.body,
    required this.type,
  });

  final String emoji;
  final String title;
  final String body;
  final NotificationType type;

  factory AppNotification.fromType(NotificationType type) {
    return switch (type) {
      NotificationType.donationReceived => const AppNotification(
          emoji: '📦',
          title: 'Doação Recebida',
          body: 'Sua doação foi recebida no ponto de coleta.',
          type: NotificationType.donationReceived,
        ),
      NotificationType.donationInTransit => const AppNotification(
          emoji: '🚚',
          title: 'Em Transporte',
          body: 'Sua doação está a caminho da ONG.',
          type: NotificationType.donationInTransit,
        ),
      NotificationType.donationDelivered => const AppNotification(
          emoji: '❤️',
          title: 'Entregue com Sucesso!',
          body: 'Sua doação foi entregue com sucesso à ONG.',
          type: NotificationType.donationDelivered,
        ),
      NotificationType.cashbackReceived => const AppNotification(
          emoji: '💰',
          title: 'Cashback Social',
          body: 'Você recebeu créditos de Cashback Social.',
          type: NotificationType.cashbackReceived,
        ),
      NotificationType.impactScoreUpdated => const AppNotification(
          emoji: '🎯',
          title: 'Impact Score',
          body: 'Seu Impact Score aumentou! Confira seu perfil.',
          type: NotificationType.impactScoreUpdated,
        ),
    };
  }
}

/// Serviço de notificações — arquitetura pronta para Firebase Cloud Messaging.
///
/// Em modo de demonstração, use [NotificationService.simulate] para disparar
/// notificações localmente sem necessitar de credenciais Firebase.
///
/// ─────────────────────────────────────────────────────────────────────────
/// COMO HABILITAR O FCM REAL:
/// 1. Adicione ao pubspec.yaml: firebase_core, firebase_messaging
/// 2. Execute no terminal: flutterfire configure
///    (gera automaticamente lib/firebase_options.dart)
/// 3. Descomente o bloco initFCM() abaixo
/// 4. Chame await NotificationService.initFCM() em main(), antes de runApp()
/// 5. Para Android: adicione google-services.json em android/app/
/// 6. Para Web: o flutterfire configure configura o index.html automaticamente
/// ─────────────────────────────────────────────────────────────────────────
class NotificationService {
  static final StreamController<AppNotification> _controller =
      StreamController<AppNotification>.broadcast();

  static Stream<AppNotification> get stream => _controller.stream;

  /// Simula uma notificação FCM localmente. Ideal para demos e testes.
  static void simulate(NotificationType type) {
    _controller.add(AppNotification.fromType(type));
  }

  // ── Integração FCM Real ── Descomente após configurar Firebase ──────────
  //
  // static Future<void> initFCM() async {
  //   await Firebase.initializeApp(
  //     options: DefaultFirebaseOptions.currentPlatform,
  //   );
  //   final messaging = FirebaseMessaging.instance;
  //   await messaging.requestPermission(
  //     alert: true,
  //     badge: true,
  //     sound: true,
  //   );
  //   // Notificações com app em primeiro plano
  //   FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //     _controller.add(_fromRemoteMessage(message));
  //   });
  //   // Notificações com app em background/encerrado
  //   FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  //     _controller.add(_fromRemoteMessage(message));
  //   });
  //   // Handler de background (isolate separado)
  //   FirebaseMessaging.onBackgroundMessage(_backgroundHandler);
  // }
  //
  // static AppNotification _fromRemoteMessage(RemoteMessage message) {
  //   final type = NotificationType.values.firstWhere(
  //     (t) => t.name == message.data['type'],
  //     orElse: () => NotificationType.donationReceived,
  //   );
  //   return AppNotification.fromType(type);
  // }
  //
  // @pragma('vm:entry-point')
  // static Future<void> _backgroundHandler(RemoteMessage message) async {
  //   await Firebase.initializeApp(
  //     options: DefaultFirebaseOptions.currentPlatform,
  //   );
  // }
}

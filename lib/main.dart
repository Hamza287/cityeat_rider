import 'dart:io'; // ✅ Needed for Platform checks
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider/app/app.bottomsheets.dart';
import 'package:rider/app/app.dialogs.dart';
import 'package:rider/app/app.locator.dart';
import 'package:rider/app/app.logger.dart';
import 'package:rider/app/app.router.dart';
import 'package:rider/constants/app_theme.dart';
import 'package:stacked_services/stacked_services.dart';
import 'firebase_options.dart';
import 'package:device_info_plus/device_info_plus.dart';

//Changes made in this file for Firebase Topics

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
AudioPlayer player = AudioPlayer();

Future<void> main() async {
  await ScreenUtil.ensureScreenSize();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Disable landscape mode
  SystemChrome.setPreferredOrientations(
    [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown],
  );

  await setupLocator();
  await requestNotificationPermissionAndSubscribe();
  setupDialogUi();
  setupBottomSheetUi();

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
  runApp(const MainApp());
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  final log = getLogger('main');
  await Firebase.initializeApp();

  const alarmAudioPath = "mp3/custom_sound.mp3";
  player.play(AssetSource(alarmAudioPath));
  log.i('Handling a background message: ${message.messageId}');
  log.i('Notification Message is: ${message.toMap()}');
}

Future<void> requestNotificationPermissionAndSubscribe() async {
  final messaging = FirebaseMessaging.instance;

  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    try {
      String? token = await messaging.getToken();
      debugPrint("FCM Token: $token");

      // Check if running on iOS and not on macOS
      if (defaultTargetPlatform == TargetPlatform.iOS && !Platform.isMacOS) {
        final deviceInfo = DeviceInfoPlugin();
        final iosInfo = await deviceInfo.iosInfo;
        final isSimulator = !iosInfo.isPhysicalDevice;

        if (!isSimulator) {
          String? apnsToken;
          int retries = 5;

          while (retries-- > 0) {
            try {
              apnsToken = await messaging.getAPNSToken();
              if (apnsToken != null) {
                debugPrint("Retrieved APNS Token: $apnsToken");
                break;
              }
            } catch (e) {
              debugPrint("Error while retrieving APNS token: $e");
            }
            await Future.delayed(const Duration(seconds: 1));
          }

          if (apnsToken == null) {
            debugPrint(
                "APNS token not available after retries. Skipping topic subscription.");
            return;
          }
        } else {
          debugPrint("Running on iOS Simulator — skipping APNs token check.");
        }
      }

      await messaging.subscribeToTopic("rider");
      debugPrint("Subscribed to 'rider' topic.");
    } catch (e) {
      debugPrint("Error in notification setup: $e");
    }
  } else {
    debugPrint("User declined or has not accepted notification permissions.");
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context);
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      child: MaterialApp(
        initialRoute: Routes.startupView,
        debugShowCheckedModeBanner: false,
        onGenerateRoute: StackedRouter().onGenerateRoute,
        navigatorKey: StackedService.navigatorKey,
        theme: AppThemes().lightTheme,
        navigatorObservers: [
          StackedService.routeObserver,
        ],
        builder: (context, child) {
          return child ?? Container();
        },
      ),
    );
  }
}

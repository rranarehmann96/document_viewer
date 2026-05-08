import 'package:document_viewer/app/main_screen.dart';
import 'package:get/get.dart';
import 'package:document_viewer/splash/splash_binding.dart';
import 'package:document_viewer/splash/splash_view.dart';
import '../modules/viewer/bindings/viewer_binding.dart';
import '../modules/viewer/views/viewer_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = '/main';

  static final routes = <GetPage>[
    GetPage(
      name: '/splash',
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: '/main',
      page: () => const MainScreen(),
    ),
    GetPage(
      name: Routes.VIEWER,
      page: () => const ViewerView(),
      binding: ViewerBinding(),
    ),
   
  ];
}
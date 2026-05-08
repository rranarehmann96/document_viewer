import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'modules/home/controllers/home_controller.dart';
import 'modules/home/views/home_view.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(HomeController());

    return const Scaffold(
      body: SafeArea(
        child: HomeView(),
      ),
    );
  }
}

class TabView extends StatelessWidget {
  const TabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return const HomeView();
    });
  }
}

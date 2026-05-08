import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:permission_handler/permission_handler.dart';

class SplashController extends GetxController {
  final RxBool permissionGranted = false.obs;
  @override
  void onReady() {
    super.onReady();
    // Splash ko short rakhna: permission logic ke baad Home open.
    checkPermissions();
  }

  Future<void> checkPermissions() async {
    permissionGranted.value = false;
    final status = await Permission.manageExternalStorage.request();

    permissionGranted.value = status.isGranted;
    if (status.isGranted) {
      Get.offAllNamed('/main');
    } else {
      Get.snackbar(
        'Permission Required',
        'Tap to retry or grant in settings',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
        onTap: (_) async {
  await openAppSettings();
  checkPermissions();
},
      );
    }
  }
}


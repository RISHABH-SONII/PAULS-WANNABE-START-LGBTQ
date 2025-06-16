import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ubuntu/app_controller.dart';

import 'Tab.dart';
import 'Welcome.dart';
import 'auth/login.dart';

class Splash extends StatelessWidget {
  final AppController appController = Get.find<AppController>();

  @override
  Widget build(BuildContext context) {
    // return Scaffold(
    //   body: Center(
    //     child: Container(
    //       child: Text("Splash Screen"),
    //     ),
    //   ),
    // );
    return Obx(() {
      if (appController.isLoading.value) {
        print("under first condition ::::::");
        return Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Container(
                  height: 120,
                  width: 200,
                  child: Image.asset(
                    "asset/tharky.png",
                    fit: BoxFit.contain,
                  )),
            ));
      } else if (!appController.isRegistered.value) {
        return Login();
      } else if (!appController.isAuth.value) {
        return Welcome();
      } else {
        return Tabbar(null, null);
      }
    });
  }
}

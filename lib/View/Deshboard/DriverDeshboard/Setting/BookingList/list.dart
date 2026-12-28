import 'package:driver_app_alpha/Component/brightness.dart';
import 'package:driver_app_alpha/Controller/navigationController.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Setting/Component/message.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Setting/Component/navigation_type.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Setting/Component/privacyPolicy.dart';
import 'package:driver_app_alpha/Services/biometric_auth_service.dart';
import 'package:driver_app_alpha/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  double get _sliderVal => 0.5;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ThemeController>();
    final AmountController amountController = Get.find();
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 91, 19, 128),
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const Text(
          "Settings",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        // actions: const [
        //   Padding(
        //     padding: EdgeInsets.all(8.0),
        //     child: Text("v 103.14", style: TextStyle(color: Colors.white)),
        //   ),
        // ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 2.0, top: 20.0, right: 2.0),
          child: Column(
            children: [
              // ----------------- Night Mood -------------------------------
              Container(
                height: 60,
                color: theme.cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.dark_mode_outlined, size: 30),
                      const SizedBox(width: 10),
                      Text(
                        "Night Mode",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: theme.textTheme.bodyMedium!.color,
                        ),
                      ),
                      const Spacer(),
                      Obx(
                        () => Switch(
                          value: controller.isDark.value,
                          onChanged: (value) {
                            controller.toggleTheme();
                            print("Switch clicked: ${controller.isDark.value}");
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Divider(height: 2),

              // ----------------- Brightness Slider -------------------------------
              GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return BrightnessWidget();
                    },
                  );
                },
                child: Container(
                  height: 60,
                  color: theme.cardColor,
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Icon(Icons.brightness_4_outlined, size: 30),
                        SizedBox(width: 10),
                        Text(
                          "Change Brightness",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            color: theme.textTheme.bodyMedium!.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 2),

              // ----------------- Add Message  -------------------------------
              GestureDetector(
                onTap: () {
                  Get.to(const SettingsMessageScreen());
                },
                child: Container(
                  height: 60,
                  color: theme.cardColor,
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Icon(Icons.post_add_outlined, size: 30),
                        SizedBox(width: 10),
                        Text(
                          "Add Message Template",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            color: theme.textTheme.bodyMedium!.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 2),

              // ----------------- Sync Settings -------------------------------
              GestureDetector(
                // onTap: () => Sync_Widget(),
                child: Container(
                  height: 60,
                  color: theme.cardColor,
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Icon(Icons.settings_suggest_rounded, size: 30),
                        SizedBox(width: 10),
                        Text(
                          "Sync Settings",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            color: theme.textTheme.bodyMedium!.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 2),

              // ----------------- Navigation Type -------------------------------
              GestureDetector(
                onTap: () => Get.bottomSheet(NavigationType()),
                child: Container(
                  height: 60,
                  color: theme.cardColor,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      children: [
                        const Icon(Icons.navigation, size: 30),
                        const SizedBox(width: 10),
                        Text(
                          "Navigation Type",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            color: theme.textTheme.bodyMedium!.color,
                          ),
                        ),
                        const Spacer(),
                        Obx(() {
                          final navCtrl = Get.isRegistered<NavigationController>()
                              ? Get.find<NavigationController>()
                              : Get.put(NavigationController(), permanent: true);
                          final val = navCtrl.groupValue.value;
                          String label = "Google";
                          if (val == 2) {
                            label = "Waze";
                          }
                          // else if (val == 3) {
                          //   label = "Here We Go";
                          // } else if (val == 4) {
                          //   label = "All";
                          // }
                          return Text(
                            label,
                            style: TextStyle(
                              color: theme.textTheme.bodyMedium!.color?.withOpacity(0.6),
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        }),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 2),

              // ----------------- Privacy Policy -------------------------------
              GestureDetector(
                onTap: () {
                  Get.to(const PrivacyPolicy());
                },
                child: Container(
                  height: 60,
                  color: theme.cardColor,
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Icon(Icons.privacy_tip, size: 30),
                        SizedBox(width: 10),
                        Text(
                          "Privacy Policy",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            color: theme.textTheme.bodyMedium!.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 2),

              const SizedBox(height: 10.0),

              // ----------------- Hide Earning -------------------------------
              Container(
                height: 60,
                color: theme.cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.bar_chart_rounded, size: 30),
                      const SizedBox(width: 10),
                      Text(
                        "Hide Earning",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: theme.textTheme.bodyMedium!.color,
                        ),
                      ),
                      const Spacer(),
                      Obx(
                        () => Switch(
                          value: amountController.hideAmount.value,
                          onChanged: (value) {
                            amountController.hideAmount.value = value;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 2),

              const SizedBox(height: 10.0),

              // ----------------- Fingerprint Login ---------------------------
              Builder(
                builder: (context) {
                  final RxBool isFingerprintEnabled = BiometricAuthService.isBiometricLoginEnabled().obs;
                  return Container(
                    height: 60,
                    color: theme.cardColor,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          const Icon(Icons.fingerprint, size: 30),
                          const SizedBox(width: 10),
                          Text(
                            "Fingerprint Login",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: theme.textTheme.bodyMedium!.color,
                            ),
                          ),
                          const Spacer(),
                          Obx(
                            () => Switch(
                              value: isFingerprintEnabled.value,
                              onChanged: (value) {
                                isFingerprintEnabled.value = value;
                                BiometricAuthService.setBiometricLoginEnabled(value);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 2),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:driver_app_alpha/Component/preload_navigation.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/View/Auth/Controller/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Component/Network/API.dart';

class TokenScreen extends StatelessWidget {
  const TokenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AuthController controller = Get.find<AuthController>();

  Future<void> _launchDialer(String phoneNumber) async {
    await Api().makeCompanyPhoneCall(fallbackNumber: phoneNumber);
  }


    return Scaffold(
      resizeToAvoidBottomInset: true,

      body: Stack(
        children: [
          const Opacity(opacity: 0.2),
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/Tokenbg.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height,
                ),

                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // IconButton(
                      //   onPressed: () => Navigator.pop(context),
                      //   icon: const Icon(
                      //     Icons.arrow_back,
                      //     color: Colors.white,
                      //     size: 30,
                      //   ),
                      // ),

                      const SizedBox(height: 220),

                      Center(
                        child: Text(
                          'Please Enter the\nRegister Token Number',
                          textAlign: TextAlign.center,
                          style: gilroyMedium(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),

                      TextField(
                        controller: controller.nTG,
                        textAlign: TextAlign.left,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9 ]')),
                          LengthLimitingTextInputFormatter(5),
                        ],
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          hintText: 'NTG 00',

                          hintStyle: gilroyMedium(color: Colors.grey),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 20,
                            horizontal: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        style: const TextStyle(fontSize: 22),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Forget token number?',
                            style: gilroyMedium(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                                //Navigator.pop(context);
                              _launchDialer("01424202020"); // Admin number
                            },
                            child: Text(
                              'ASK ADMIN',
                              style: gilroyMedium(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 40),

                      Center(
                        child: Obx(() {
                          final bool isLoading = controller.NTGLoad.value;
                          return ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () {
                                    controller.verifyNTG();
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              disabledBackgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 90,
                                vertical: 19,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: isLoading
                                ? const ButtonLoadingSpinner(size: 24)
                                : Text(
                                    'Confirm',
                                    style: gilroyMedium(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          );
                        }),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

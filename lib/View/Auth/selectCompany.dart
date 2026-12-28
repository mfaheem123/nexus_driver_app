// import 'package:driver_app_alpha/Component/Network/API.dart';
// import 'package:driver_app_alpha/Component/color.dart';
// import 'package:driver_app_alpha/Component/textStyle.dart';
// import 'package:driver_app_alpha/Routes/app_pages.dart';
// import 'package:driver_app_alpha/View/Auth/Controller/auth_controller.dart';
// import 'package:get/get.dart';
// import 'package:flutter/material.dart';
// import 'package:driver_app_alpha/Location/location_controller.dart';
// import 'package:driver_app_alpha/Location/location_services.dart';
// import '../Deshboard/DriverDeshboard/DriverDeshboard/model/driver_detail_model.dart' ;
//
// class SelectCompany extends StatefulWidget {
//   const SelectCompany({super.key});
//
//   @override
//   State<SelectCompany> createState() => _SelectCompanyState();
// }
//
// class _SelectCompanyState extends State<SelectCompany> {
//
//
//   AuthController authController = Get.isRegistered<AuthController>()
//       ? Get.find<AuthController>()
//       : Get.put(AuthController());
//
//   LocationController locationController = Get.put(LocationController(), permanent: true);
//
// @override
// void initState() {
//   super.initState();
//
//   WidgetsBinding.instance.addPostFrameCallback((_)async {
//     handleStartupFlow();
//   });
// }
//
//   Future<void> handleStartupFlow() async {
//   // 1. Check location first
//   await LocationService.instance.getUserLocation(
//     controller: locationController,
//   );
//
// }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return Scaffold(
//       backgroundColor: theme.scaffoldBackgroundColor,
//       body: Center(
//         child: Obx(() {
//           if (locationController.isAccessingLocation.value) {
//             return const Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 CircularProgressIndicator(),
//                 SizedBox(height: 10),
//                 Text("Accessing Location..."),
//               ],
//             );
//           }
//
//           if (locationController.errorDescription.value.isNotEmpty ||
//               locationController.userLocation.value == null) {
//             return Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(
//                   locationController.errorDescription.value,
//                   style: const TextStyle(color: Colors.red, fontSize: 18),
//                 ),
//                 const SizedBox(height: 20),
//                 ElevatedButton(
//                   onPressed: () {
//                     LocationService.instance.getUserLocation(
//                       controller: locationController,
//                     );
//                   },
//                   child: const Text("Retry"),
//                 ),
//               ],
//             );
//           }
//           return GetBuilder<AuthController>(
//             builder: (_) {
//               return _mainUI(theme);
//             },
//           );
//           // return _mainUI(theme);
//         }),
//       ),
//     );
//   }
//
//   Widget _mainUI(theme) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 18.0),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           SizedBox(
//             height: 160,
//             width: 200,
//             child:Image.asset(
//               "assets/nexuslogo.png",
//               fit: BoxFit.contain,
//             ),
//           ),
//           // const CircleAvatar(
//           //   radius: 70,
//           //   backgroundImage: AssetImage("assets/nexuslogo.png"),
//           // ),
//
//           const SizedBox(height: 15),
//
//           Text(
//             "Driver",
//             style: gilroySemiBold(
//               color: theme.textTheme.bodyMedium!.color,
//               fontSize: 30,
//             ),
//           ),
//
//           const SizedBox(height: 30),
//
//           TextFormField(
//             controller: authController.companyID,
//             keyboardType: TextInputType.number,
//             // onChanged: (value) async {
//             //   if (value.isNotEmpty) {
//             //
//             //     await authController.selectCompany();
//             //     _openBottomSheet();
//             //   }
//             // },
//             decoration: InputDecoration(
//               filled: true,
//               fillColor: theme.primaryColor,
//               contentPadding: const EdgeInsets.symmetric(
//                 vertical: 15,
//                 horizontal: 60,
//               ),
//               hintText: 'Authentication Token',
//             ),
//             style: const TextStyle(fontSize: 22, color: Colors.white),
//           ),
//
//           const SizedBox(height: 20),
//
//           // ---------------------------
//           //  Authenticate Button
//           // ---------------------------
//           SizedBox(
//             width: double.infinity,
//             child: ElevatedButton(
//               //onPressed: () => Get.toNamed(Routes.loginScreen),
//               onPressed: () async {
//                 await authController.selectCompany();
//
//                 if (authController.selectCompanyModel?.drivers != null &&
//                     authController.selectCompanyModel!.drivers!.isNotEmpty) {
//
//                   _openBottomSheet();
//
//                 } else {
//                   Get.snackbar("Alert", "No Drivers Found");
//                 }
//               },
//               child: Text(
//                 'Authenticate',
//                 style: gilroyMedium(
//                   color: theme.elevatedButtonTheme.style?.foregroundColor
//                       ?.resolve(<WidgetState>{}),
//                   fontSize: 20,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _openBottomSheet() {
//     List filtered = List.from(authController.selectCompanyModel!.drivers ?? []);
//     TextEditingController searchController = TextEditingController();
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setState) {
//             return Padding(
//               padding: EdgeInsets.only(
//                 left: 16,
//                 right: 16,
//                 top: 16,
//                 bottom: MediaQuery.of(context).viewInsets.bottom, // keyboard fix
//               ),
//              // padding: const EdgeInsets.all(16),
//               child: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     TextField(
//                       controller: searchController,
//                       decoration: const InputDecoration(
//                         prefixIcon: Icon(Icons.search),
//                         hintText: "Search driver...",
//                         hintStyle: TextStyle(color: Colors.black)
//                       ),
//                       onChanged: (value) {
//                         setState(() {
//                           filtered = (authController.selectCompanyModel?.drivers ?? [])
//                               .where((d) =>
//                               (d.username ?? "No Data")
//                                   .toLowerCase()
//                                   .contains(value.toLowerCase()))
//                               .toList();
//                           // filtered = (authController.selectCompanyModel!.drivers ?? []).where((d) =>
//                           //     (d.username ?? "No Data")
//                           //         .toLowerCase().contains(value.toLowerCase())).cast<Driver>().toList();
//                         }
//                         );
//                       },
//                     ),
//
//                     const SizedBox(height: 10),
//
//                     ConstrainedBox(
//                       constraints: const BoxConstraints(maxHeight: 250),
//                       child: Scrollbar(
//                         thumbVisibility: false,
//                         thickness: 6,
//                         radius: const Radius.circular(10),
//                         child: ListView.builder(
//                           physics: const BouncingScrollPhysics(),
//                           itemCount: filtered.length,
//                           itemBuilder: (context, index) {
//                             final driver = filtered[index];
//
//                             return ListTile(
//                               title: Text(driver.username ?? "No Name"),
//                               onTap: () async {
//                                 authController.DriverUserName.text =
//                                     driver.username ?? "No Data";
//
//                                 // ✅ IMPORTANT: company selected save karo
//                                 Api().sp.write('company_selected', true);
//                                 Api().sp.write('company_id', authController.companyID.text);
//                                 print("company_id' ============================================, ${authController.companyID.text}");
//                                 print("company_selected: =============================================....${Api().sp.read('company_selected')}");
//
//                                 await Api().sp.write('selected_driver_name', driver.username ?? "",);
//
//                                 await Api().sp.write('selected_driver_id', driver.id?.toString() ?? "",
//                                 );
//
//                                 print("Driver Name: ${Api().sp.read('selected_driver_name')}");
//                                 print("Driver ID: ${Api().sp.read('selected_driver_id')}");
//                                 // ✅ IMPORTANT
//                                 //Get.offAllNamed(Routes.initial);
//                                 Get.toNamed(Routes.loginScreen);
//                               },
//                               // onTap: () {
//                               //   authController.DriverUserName.text =
//                               //       driver.username ?? "No Data";Navigator.pop(context);
//                               //  Get.toNamed(Routes.loginScreen);
//                               // },
//                             );
//                           },
//                         ),
//                       )
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
// }

import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/Component/color.dart';
import 'package:driver_app_alpha/Component/textStyle.dart';
import 'package:driver_app_alpha/Routes/app_pages.dart';
import 'package:driver_app_alpha/View/Auth/Controller/auth_controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:driver_app_alpha/Location/location_controller.dart';
import 'package:driver_app_alpha/Location/location_services.dart';
import 'package:driver_app_alpha/Component/notification_disclosure_dialog.dart';
import 'package:geolocator/geolocator.dart'; // 🌍 Imported for opening settings toggles
import '../Deshboard/DriverDeshboard/DriverDeshboard/model/driver_detail_model.dart' ;

class SelectCompany extends StatefulWidget {
  const SelectCompany({super.key});

  @override
  State<SelectCompany> createState() => _SelectCompanyState();
}

class _SelectCompanyState extends State<SelectCompany> {

  AuthController authController = Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController());

  LocationController locationController = Get.put(LocationController(), permanent: true);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_)async {
      handleStartupFlow();
    });
  }

  Future<void> handleStartupFlow() async {
    // 1. Check location first
    await LocationService.instance.getUserLocation(
      controller: locationController,
    );
    // 2. Location allow hone ke baad notification disclosure popup dikhana
    await showNotificationDisclosureDialog();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: _mainUI(theme),
          ),
        ),
      ),
    );
  }

  Widget _mainUI(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 140,
            width: 280,
            child: Image.asset(
              "assets/cabflow_logo.png",
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(height: 15),

          Text(
            "Welcome to CabFlow",
            style: gilroySemiBold(
              color: theme.textTheme.bodyMedium?.color ?? Colors.white,
              fontSize: 30,
            ),
          ),
          Text(
            "Continue your journey",
            style: gilroySemiBold(
              color: theme.textTheme.bodyMedium?.color ?? Colors.white,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 30),

          TextFormField(
            controller: authController.companyID,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              filled: true,
              fillColor: theme.primaryColor,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 15,
                horizontal: 60,
              ),
              hintText: 'Enter Company ID',
            ),
            style: const TextStyle(fontSize: 22, color: Colors.white),
          ),

          const SizedBox(height: 20),

          // ---------------------------
          //  Authenticate Button
          // ---------------------------
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await authController.selectCompany();

                if (authController.selectCompanyModel?.drivers != null &&
                    authController.selectCompanyModel!.drivers!.isNotEmpty) {
                  _openBottomSheet();
                } else {
                  Get.snackbar("Alert", "No Drivers Found");
                }
              },
              child: Text(
                'Confirm',
                style: gilroyMedium(
                  color: theme.elevatedButtonTheme.style?.foregroundColor
                      ?.resolve(<WidgetState>{}),
                  fontSize: 20,
                ),
              ),
            ),
          ),

          // Non-blocking location status indicator
          Obx(() {
            if (locationController.isAccessingLocation.value) {
              return Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Updating location...",
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              );
            }
            if (locationController.errorDescription.value.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Text(
                  locationController.errorDescription.value,
                  style: const TextStyle(fontSize: 12, color: Colors.orange),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  void _openBottomSheet() {
    List filtered = List.from(authController.selectCompanyModel!.drivers ?? []);
    TextEditingController searchController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: searchController,
                      decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: "Search driver...",
                          hintStyle: TextStyle(color: Colors.black)
                      ),
                      onChanged: (value) {
                        setState(() {
                          filtered = (authController.selectCompanyModel?.drivers ?? [])
                              .where((d) =>
                              (d.username ?? "No Data")
                                  .toLowerCase()
                                  .contains(value.toLowerCase()))
                              .toList();
                        });
                      },
                    ),

                    const SizedBox(height: 10),

                    ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 250),
                        child: Scrollbar(
                          thumbVisibility: false,
                          thickness: 6,
                          radius: const Radius.circular(10),
                          child: ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final driver = filtered[index];

                              return ListTile(
                                title: Text(driver.username ?? "No Name"),
                                onTap: () async {
                                  authController.DriverUserName.text =
                                      driver.username ?? "No Data";

                                  Api().sp.write('company_selected', true);
                                  Api().sp.write('company_id', authController.companyID.text);
                                  print("company_id' ============================================, ${authController.companyID.text}");
                                  print("company_selected: =============================================....${Api().sp.read('company_selected')}");

                                  await Api().sp.write('selected_driver_name', driver.username ?? "",);
                                  await Api().sp.write('selected_driver_id', driver.id?.toString() ?? "",
                                  );

                                  print("Driver Name: ${Api().sp.read('selected_driver_name')}");
                                  print("Driver ID: ${Api().sp.read('selected_driver_id')}");
                                  Get.toNamed(Routes.loginScreen);
                                },
                              );
                            },
                          ),
                        )
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
import 'package:get/get.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Message/Controller/driver_chat_controller.dart';

class ChatController extends GetxController {
  var messages = <String>[].obs;
  var text = "".obs;

  void sendMessage() {
    if (text.value.trim().isEmpty) return;
    messages.insert(0, text.value.trim());
    if (Get.isRegistered<DriverChatController>()) {
      Get.find<DriverChatController>().sendMessage(text.value.trim());
    }
    text.value = "";
  }
}

class WayController extends GetxController {
  RxBool viaLocation = false.obs;
}
import 'package:driver_app_alpha/Controller/navigationController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NavigationType extends StatelessWidget {
  NavigationType({super.key});

  final NavigationController _controller = Get.isRegistered<NavigationController>()
      ? Get.find<NavigationController>()
      : Get.put(NavigationController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top drag indicator
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Header
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Get.back();
                    },
                    icon: const Icon(Icons.arrow_back, size: 24),
                  ),
                  const SizedBox(width: 20),
                  Text(
                    "Select Navigation Map",
                    style: TextStyle(
                      color: theme.textTheme.bodyMedium!.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 19.0,
                    ),
                  ),
                ],
              ),
              const Divider(),

              // Options
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child: Column(
                  children: [
                    _buildOptionRow(
                      title: "Google Maps",
                      value: 1,
                      icon: Icons.map,
                      iconColor: Colors.blue,
                      theme: theme,
                    ),
                    const SizedBox(height: 6),
                    _buildOptionRow(
                      title: "Waze",
                      value: 2,
                      icon: Icons.navigation,
                      iconColor: Colors.cyan,
                      theme: theme,
                    ),
                    // const SizedBox(height: 6),
                    // _buildOptionRow(
                    //   title: "Here We Go",
                    //   value: 3,
                    //   icon: Icons.explore,
                    //   iconColor: Colors.teal,
                    //   theme: theme,
                    // ),
                    // const SizedBox(height: 6),
                    // _buildOptionRow(
                    //   title: "All (Choose each time)",
                    //   value: 4,
                    //   icon: Icons.apps,
                    //   iconColor: const Color.fromARGB(255, 91, 19, 128),
                    //   theme: theme,
                    // ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionRow({
    required String title,
    required int value,
    required IconData icon,
    required Color iconColor,
    required ThemeData theme,
  }) {
    return Obx(() {
      final isSelected = _controller.groupValue.value == value;
      return InkWell(
        onTap: () {
          _controller.setNavigationType(value);
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color.fromARGB(255, 91, 19, 128).withOpacity(0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(width: 14),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
                  color: theme.textTheme.bodyMedium!.color,
                ),
              ),
              const Spacer(),
              Transform.scale(
                scale: 1.2,
                child: Radio<int>(
                  value: value,
                  groupValue: _controller.groupValue.value,
                  activeColor: const Color.fromARGB(255, 91, 19, 128),
                  onChanged: (val) {
                    if (val != null) {
                      _controller.setNavigationType(val);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddsuggestionWidget extends StatelessWidget {
  final Function(String)? onSelect;

  AddsuggestionWidget({super.key, this.onSelect});

  final List<String> suggestions = [
    "PASSENGER ON BOARD",
    "BOOK ME ON",
    "I AM GOING ON BREAK",
    "I AM FINISHING FOR THE DAY",
    "I AM BASE",
    "I AM CLEAR",
    "PASSENGER TAKING MULTIPLE STOPS",
    "GOING ON BREAK AFTER THIS JOB",
    "MEET AND GREET CHANGES FOR THIS JOB",
    "STUCK IN TRAFFIC",
    "CALL ME",
    "I AM GOING HOME",
  ];

  @override
  Widget build(BuildContext context) {
    const brandPurple = Color.fromARGB(255, 91, 19, 128);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.48,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          const SizedBox(height: 10),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.only(left: 18, right: 10, top: 6, bottom: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.bolt_rounded, size: 20, color: brandPurple),
                    SizedBox(width: 8),
                    Text(
                      "QUICK TEMPLATES",
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: brandPurple,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20, color: Colors.grey),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 0.8, color: Colors.grey.shade200),

          // List
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              itemCount: suggestions.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                thickness: 0.6,
                color: Colors.grey.shade200,
              ),
              itemBuilder: (context, index) {
                final item = suggestions[index];
                return InkWell(
                  onTap: () {
                    if (onSelect != null) {
                      onSelect!(item);
                    }
                    Get.back();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: brandPurple,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 12,
                          color: Colors.grey.shade400,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

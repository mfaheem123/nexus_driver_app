import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Displays a payment type dropdown populated from `enumerations/payment-types/`
/// and shows a Stripe payment QR code from `service/pay` when "Credit Card" is selected.
class PaymentTypeQrSection extends StatelessWidget {
  final String bookingId;
  final double totalFare;
  final List<Map<String, dynamic>> paymentTypes;
  final bool isLoading;
  final String? selectedPaymentTypeId;
  final ValueChanged<String?> onChanged;
  final VoidCallback? onRetry;
  final String? stripePaymentUrl;
  final double? stripePaymentFare;
  final bool isLoadingStripeQr;
  final String? stripeQrError;
  final bool paymentReceived;
  final VoidCallback? onRefreshStripeQr;

  const PaymentTypeQrSection({
    super.key,
    required this.bookingId,
    required this.totalFare,
    required this.paymentTypes,
    required this.isLoading,
    required this.selectedPaymentTypeId,
    required this.onChanged,
    this.onRetry,
    this.stripePaymentUrl,
    this.stripePaymentFare,
    this.isLoadingStripeQr = false,
    this.stripeQrError,
    this.paymentReceived = false,
    this.onRefreshStripeQr,
  });

  String _formatName(String rawName) {
    return rawName
        .trim()
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }

  static bool isCreditCardType(List<Map<String, dynamic>> paymentTypes, String? selectedId) {
    if (selectedId == null) return false;
    for (final item in paymentTypes) {
      if (item['id']?.toString() == selectedId) {
        final name = (item['name']?.toString() ?? '').trim().toLowerCase();
        return name == 'credit card';
      }
    }
    return false;
  }

  bool get _isCreditCardSelected => isCreditCardType(paymentTypes, selectedPaymentTypeId);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bool hasValidSelection = selectedPaymentTypeId != null &&
        paymentTypes.any((e) => e['id']?.toString() == selectedPaymentTypeId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Payment Type",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: theme.hintColor,
          ),
        ),
        const SizedBox(height: 10),
        if (isLoading && paymentTypes.isEmpty)
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: const Row(
              children: [
                SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text("Loading payment types..."),
              ],
            ),
          )
        else if (paymentTypes.isEmpty)
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("No payment types available"),
                if (onRetry != null)
                  TextButton(
                    onPressed: onRetry,
                    child: const Text("Retry"),
                  ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade900 : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color.fromARGB(255, 91, 19, 128),
                width: 1.5,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: hasValidSelection ? selectedPaymentTypeId : null,
                isExpanded: true,
                hint: const Text("Select Payment Type"),
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color.fromARGB(255, 91, 19, 128),
                ),
                items: paymentTypes.map((item) {
                  final id = item['id']?.toString() ?? '';
                  final rawName = item['name']?.toString() ?? '';
                  return DropdownMenuItem<String>(
                    value: id,
                    child: Text(
                      _formatName(rawName),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        if (_isCreditCardSelected) ...[
          const SizedBox(height: 20),
          FareQrCard(
            totalFare: totalFare,
            stripePaymentUrl: stripePaymentUrl,
            stripePaymentFare: stripePaymentFare,
            isLoading: isLoadingStripeQr,
            errorText: stripeQrError,
            paymentReceived: paymentReceived,
            onRefresh: onRefreshStripeQr,
          ),
        ],
      ],
    );
  }
}

/// Displays the Stripe checkout URL QR code returned by `service/pay`.
class FareQrCard extends StatelessWidget {
  final double totalFare;
  final String? stripePaymentUrl;
  final double? stripePaymentFare;
  final bool isLoading;
  final String? errorText;
  final bool paymentReceived;
  final VoidCallback? onRefresh;

  const FareQrCard({
    super.key,
    required this.totalFare,
    this.stripePaymentUrl,
    this.stripePaymentFare,
    this.isLoading = false,
    this.errorText,
    this.paymentReceived = false,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bool hasUrl = stripePaymentUrl != null && stripePaymentUrl!.trim().isNotEmpty;
    final bool fareChanged = hasUrl &&
        stripePaymentFare != null &&
        (stripePaymentFare! - totalFare).abs() > 0.009;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color.fromARGB(255, 91, 19, 128).withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Scan QR to Pay",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 14),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  CircularProgressIndicator(
                    color: Color.fromARGB(255, 91, 19, 128),
                  ),
                  SizedBox(height: 12),
                  Text("Generating payment QR..."),
                ],
              ),
            )
          else if (hasUrl) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: QrImageView(
                data: stripePaymentUrl!.trim(),
                version: QrVersions.auto,
                size: 190,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Amount: £${(stripePaymentFare ?? totalFare).toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 91, 19, 128),
              ),
            ),
            if (paymentReceived) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 18),
                    SizedBox(width: 6),
                    Text(
                      "Payment Received",
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (fareChanged && onRefresh != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(
                  "Amount changed to £${totalFare.toStringAsFixed(2)} — Refresh QR",
                ),
              ),
            ],
          ] else ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Text(
                    errorText ?? "Could not generate payment QR.",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                  if (onRefresh != null) ...[
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 91, 19, 128),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: onRefresh,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text("Retry"),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

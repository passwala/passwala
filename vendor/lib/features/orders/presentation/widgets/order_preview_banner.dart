import 'package:flutter/material.dart';

import '../../../../core/widgets/vendor_notice.dart';

/// "Not live yet" note for the orders module.
class OrderPreviewBanner extends StatelessWidget {
  final String? message;

  const OrderPreviewBanner({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return VendorNotice(
      message:
          message ?? 'Customer orders will show here once your shop is live.',
    );
  }
}

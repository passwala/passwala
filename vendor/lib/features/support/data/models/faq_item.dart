enum FaqCategory {
  accountVerification,
  productsInventory,
  orders,
  servicesAppointments,
  eventsTickets,
  earningsPayouts,
  offersPromotions,
  securityPrivacy,
}

extension FaqCategoryExtension on FaqCategory {
  String get label {
    switch (this) {
      case FaqCategory.accountVerification:
        return 'Account & Verification';
      case FaqCategory.productsInventory:
        return 'Products & Inventory';
      case FaqCategory.orders:
        return 'Orders & Fulfillment';
      case FaqCategory.servicesAppointments:
        return 'Services & Appointments';
      case FaqCategory.eventsTickets:
        return 'Events & Tickets';
      case FaqCategory.earningsPayouts:
        return 'Earnings & Payouts';
      case FaqCategory.offersPromotions:
        return 'Offers & Promotions';
      case FaqCategory.securityPrivacy:
        return 'Security & Privacy';
    }
  }
}

class FaqItem {
  final String id;
  final FaqCategory category;
  final String question;
  final String answer;

  const FaqItem({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
  });

  static List<FaqItem> getDefaultFaqs() {
    return const [
      // Account & Verification
      FaqItem(
        id: 'FAQ-01',
        category: FaqCategory.accountVerification,
        question: 'How long does merchant document verification take?',
        answer:
            'Passwala compliance officers manually inspect business registration proofs and identity documents. Verification reviews are conducted during standard business operating days.',
      ),
      FaqItem(
        id: 'FAQ-02',
        category: FaqCategory.accountVerification,
        question: 'What business registration documents are accepted?',
        answer:
            'Passwala accepts valid GST Certificates, Shop & Establishment Licenses, Udyam MSME Registration certificates, or Municipal Trade Licenses matching the registered legal owner name.',
      ),
      FaqItem(
        id: 'FAQ-03',
        category: FaqCategory.accountVerification,
        question:
            'Can I change my registered business category after registration?',
        answer:
            'Business categories are bound to your registration contract. If you need to expand from retail shop to services or event hosting, contact Passwala merchant support for profile migration.',
      ),

      // Products & Inventory
      FaqItem(
        id: 'FAQ-04',
        category: FaqCategory.productsInventory,
        question: 'How do low-stock alerts work for retail inventory?',
        answer:
            'When an item\'s in-stock inventory count drops below the defined threshold (default: 5 units), Passwala marks the item with a Low Stock badge and surfaces it on your inventory dashboard.',
      ),
      FaqItem(
        id: 'FAQ-05',
        category: FaqCategory.productsInventory,
        question: 'Can I add product variants like sizes and colors?',
        answer:
            'Yes. In the product catalog editor, you can create SKU variants with separate pricing, inventory counts, and barcode identifiers for each variant option.',
      ),

      // Orders
      FaqItem(
        id: 'FAQ-06',
        category: FaqCategory.orders,
        question: 'What is the standard order acceptance window?',
        answer:
            'Vendors should review and accept incoming customer orders promptly. Orders remaining unconfirmed may trigger customer notification updates or automatic dispatch reassignment.',
      ),
      FaqItem(
        id: 'FAQ-07',
        category: FaqCategory.orders,
        question: 'How are customer cancellations handled?',
        answer:
            'If a customer requests cancellation prior to order packing or dispatch, the transaction status updates to Cancelled and the order value is refunded through the original payment channel.',
      ),

      // Services & Appointments
      FaqItem(
        id: 'FAQ-08',
        category: FaqCategory.servicesAppointments,
        question: 'How does client appointment rescheduling work?',
        answer:
            'Rescheduled slots require mutual customer and vendor acceptance. A pending booking remains pending after proposing a new time slot until verified by both parties.',
      ),
      FaqItem(
        id: 'FAQ-09',
        category: FaqCategory.servicesAppointments,
        question: 'Can I customize daily booking slot durations?',
        answer:
            'Yes. Service vendors can configure 30-minute, 45-minute, or 60-minute service windows alongside buffer travel times between customer home visits.',
      ),

      // Events & Tickets
      FaqItem(
        id: 'FAQ-10',
        category: FaqCategory.eventsTickets,
        question: 'How does QR ticket scanning work at the event entry gate?',
        answer:
            'Passwala provides high-speed optical barcode and QR scanning. Each entry pass is validated against the attendee registry to prevent duplicate ticket admissions.',
      ),
      FaqItem(
        id: 'FAQ-11',
        category: FaqCategory.eventsTickets,
        question: 'Can ticket tier quotas be modified during live sales?',
        answer:
            'Organizers can adjust unsold ticket inventory tiers. However, tiers with tickets already purchased preserve original buyer terms and conditions.',
      ),

      // Earnings & Payouts
      FaqItem(
        id: 'FAQ-12',
        category: FaqCategory.earningsPayouts,
        question:
            'When are settled earnings transferred to vendor bank accounts?',
        answer:
            'Eligible net settlement balances from fulfilled orders, completed appointments, and event sales are processed through automated NEFT/RTGS/UPI payout cycles.',
      ),
      FaqItem(
        id: 'FAQ-13',
        category: FaqCategory.earningsPayouts,
        question: 'Where can I find GST invoices for platform fees?',
        answer:
            'Monthly GST invoices and settlement deduction summaries are generated at the end of each billing cycle in your financial statements ledger.',
      ),

      // Offers & Promotions
      FaqItem(
        id: 'FAQ-14',
        category: FaqCategory.offersPromotions,
        question: 'Who bears the discount cost for vendor coupons?',
        answer:
            'Vendor-created promotional coupon discounts are deducted from the merchant\'s gross sales proceeds. Passwala sponsored coupons are co-funded per promotional campaigns.',
      ),

      // Security & Privacy
      FaqItem(
        id: 'FAQ-15',
        category: FaqCategory.securityPrivacy,
        question: 'How is customer personal information protected?',
        answer:
            'Passwala enforces end-to-end encryption and strict data minimization. Customer phone numbers and addresses are disclosed only for active order delivery and service fulfillment purposes.',
      ),
    ];
  }
}

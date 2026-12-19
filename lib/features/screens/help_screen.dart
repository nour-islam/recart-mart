import 'package:flutter/material.dart';

import 'app_shell.dart';

/// Help & Support: frequently asked questions plus an
/// About ReCart Mart section with the brand story.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Help & Support',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [deepNavy, Color(0xFF14315E)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.recycling, color: ecoGreen, size: 30),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'About ReCart Mart',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Buy • Sell • Recycle',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        color: ecoGreen,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'More than a store.. A smarter choice. ReCart Mart '
                      'lets you shop by condition first — New, Used, '
                      'Refurbished or Recycled — then by category, so '
                      'you can save money and give products a second '
                      'life instead of sending them to landfill.',
                      style: TextStyle(color: Colors.white70, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Frequently Asked Questions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: deepNavy,
                ),
              ),
              const SizedBox(height: 10),
              const _FaqTile(
                question: 'How does delivery work?',
                answer:
                    'Delivery costs EGP 60, and it is free on orders of '
                    'EGP 5,000 or more. Orders usually arrive within '
                    'about 3 days. You can follow your order from '
                    'My Account by tapping it to see its status and '
                    'estimated delivery date.',
              ),
              const _FaqTile(
                question: 'How can I pay?',
                answer:
                    'You can pay cash on delivery when your order '
                    'arrives, or pay by card at checkout through '
                    'Paymob. Remember to check the total (including '
                    'any coupon discount) before you place the order.',
              ),
              const _FaqTile(
                question: 'What do New, Used, Refurbished and Recycled mean?',
                answer:
                    '• New: brand new, never used.\n'
                    '• Used: pre-owned and in working condition, sold '
                    'by its owner at a lower price.\n'
                    '• Refurbished: checked, repaired if needed and '
                    'tested so it works like new.\n'
                    '• Recycled: made from recycled materials, or a '
                    'product given a new life instead of being thrown '
                    'away.\n'
                    'Pick a condition first, then a category — for '
                    'example Used + Electronics shows used electronics.',
              ),
              const _FaqTile(
                question: 'Are there any promo codes?',
                answer:
                    'Yes! RECART10 gives 10% off your subtotal (up to '
                    'EGP 500). GREEN15 gives 15% off (up to EGP 750) '
                    'when your cart contains at least one Used, '
                    'Refurbished or Recycled item — our thank-you for '
                    'choosing the eco-friendly option. Enter the code '
                    'at checkout.',
              ),
              const _FaqTile(
                question: 'How do I sell my items?',
                answer:
                    'Create a Seller account (or open Become a Seller '
                    'from My Account), then use the Sell / Seller '
                    'Dashboard tab to add your product with its '
                    'condition, category, price and photo. Your '
                    'listing appears in the shop right away, and you '
                    'can manage it from your dashboard.',
              ),
              const _FaqTile(
                question: 'What if something arrives not as described?',
                answer:
                    'Check your order when it arrives. If an item is '
                    'damaged or clearly not as described, contact '
                    'support as soon as possible with your order '
                    'number and we will help you with a return or '
                    'refund according to the seller\'s policy.',
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.support_agent_outlined, color: energyOrange),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Still need help?',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: deepNavy,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Email us at support@recartmart.app and '
                            'include your order number if you have one.',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: const Color(0xFFF57C00),
        collapsedIconColor: const Color(0xFF0B1F44),
        title: Text(
          question,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B1F44),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                answer,
                style: const TextStyle(color: Colors.black87, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

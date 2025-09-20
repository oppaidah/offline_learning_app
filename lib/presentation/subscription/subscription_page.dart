import 'package:flutter/material.dart';
import '../payment/payment_page.dart';

class SubscriptionPage extends StatelessWidget {
  final String token;

  const SubscriptionPage({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F1F1),
      appBar: AppBar(
        title: const Text('Subscription Plans', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose the right plan for your learning journey.',
              style: TextStyle(
                fontFamily: 'Clash Display',
                fontSize: 24,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 30),
            _buildPlanCard(
              context,
              title: 'Basic Plan',
              description: 'Unlock essential courses and features.',
              price: '\$9.99',
              isHighlighted: false,
              // --- Sample features ---
              features: [
                'Access to All Basic Courses',
                'Standard Support',
              ],
            ),
            const SizedBox(height: 15),
            _buildPlanCard(
              context,
              title: 'Pro Plan',
              description: 'Get certificates and offline access.',
              price: '\$19.99',
              isHighlighted: false,
              // --- Sample features ---
              features: [
                'Access to All Courses',
                'Certification on Completion',
                'Offline Access',
              ],
            ),
            const SizedBox(height: 15),
            _buildPlanCard(
              context,
              title: 'Premium Plan',
              description: 'Exclusive content and VIP support.',
              price: '\$29.99',
              isHighlighted: true,
              features: [
                'Access to All Courses',
                'Certification on Completion',
                'Offline Access',
                'Premium Support',
                'Access to Exclusive Content',
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(
    BuildContext context, {
    required String title,
    required String description,
    required String price,
    required bool isHighlighted,
    List<String> features = const [],
  }) {
    final bgColor = isHighlighted ? const Color(0xFF087E8B) : Colors.white;
    final textColor = isHighlighted ? Colors.white : Colors.black;
    final subtitleColor = isHighlighted ? Colors.white70 : Colors.grey.shade600;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(30),
        gradient: isHighlighted
            ? const LinearGradient(
                colors: [Color(0xFF087E8B), Color(0xFF0B3954)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontFamily: 'Clash Display', fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
                    const SizedBox(height: 8),
                    Text(description, style: TextStyle(fontSize: 12, color: subtitleColor)),
                  ],
                ),
              ),
              Text(
                price,
                style: TextStyle(fontFamily: 'Clash Display', fontSize: 24, fontWeight: FontWeight.bold, color: textColor),
              ),
            ],
          ),
          // This part now correctly displays features if they exist
          if (features.isNotEmpty) ...[
            const Divider(height: 40, color: Colors.white24),
            ...features.map((feature) => Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Row(
                children: [
                  CircleAvatar(radius: 12, backgroundColor: isHighlighted ? Colors.white : Colors.grey.shade200, child: Icon(Icons.check, size: 14, color: Colors.black)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(feature, style: TextStyle(color: textColor, fontSize: 12))),
                ],
              ),
            )).toList(),
          ],
          // --- MOVED: The button is now outside the 'if' statement ---
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PaymentPage(
                  token: token,
                  planName: title.replaceAll(' Plan', ''),
                )),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isHighlighted ? Colors.white : const Color(0xFF0B3954),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(
              'Subscribe Now',
              style: TextStyle(fontWeight: FontWeight.bold, color: isHighlighted ? const Color(0xFF0B3954) : Colors.white),
            ),
          )
        ],
      ),
    );
  }
}
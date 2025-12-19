import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/appbar.dart';
import 'package:flutter/material.dart';

class FAQScreen extends StatefulWidget {
  const FAQScreen({super.key});

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  final Map<String, bool> _expandedSections = {
    "General Questions": false,
    "For Advertiser": false,
    "For Buyers": false,
    "Technical FAQs": false,
    "Support & Feedback": false,
  };

  final Map<String, List<Map<String, String>>> _faqData = {
    "General Questions": [
      {
        "question": "What is Billboard Connect and how does it work?",
        "answer":
            "Billboard Connect is an online marketplace where advertisers can find and book available billboards for advertising.",
      },
      {
        "question": "What types of billboards are available for booking?",
        "answer": "Static billboard, Digital billboard",
      },
    ],
    "For Advertiser": [
      {
        "question": "How can I list my billboard for booking?",
        "answer":
            "You can list your billboard by signing up as an advertiser and submitting billboard details.",
      },
      {
        "question": "What are the benefits of listing my billboard?",
        "answer":
            "Increase visibility, get more bookings, and earn revenue with ease.",
      },
    ],
    "For Buyers": [
      {
        "question": "How can I book a billboard?",
        "answer":
            "Browse available billboards, select one, and complete the booking process online.",
      },
      {
        "question": "What payment methods are accepted?",
        "answer":
            "We accept credit cards, bank transfers, and digital wallets.",
      },
    ],
    "Technical FAQs": [
      {
        "question": "Can I access the platform from mobile?",
        "answer":
            "Yes, our platform is fully responsive and works on mobile, tablet, and desktop.",
      },
      {
        "question": "What if I face a technical issue?",
        "answer":
            "You can contact our support team via email or chat for assistance.",
      },
    ],
    "Support & Feedback": [
      {
        "question": "How do I contact customer support?",
        "answer":
            "You can reach us via email at support@billboardconnect.com or call our helpline.",
      },
      {
        "question": "Can I provide feedback?",
        "answer":
            "Yes! We encourage users to share their feedback to improve our platform.",
      },
    ],
  };

  void _toggleExpansion(String section) {
    setState(() {
      _expandedSections[section] = !_expandedSections[section]!;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'How Can We Help You?'),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: _expandedSections.keys.map((section) {
              return Column(
                children: [
                  //  Section Header (Expandable)
                  GestureDetector(
                    onTap: () => _toggleExpansion(section),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            section,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.surface,
                            ),
                          ),
                          Icon(
                            _expandedSections[section]!
                                ? Icons.remove
                                : Icons.add,
                            color: AppColors.surface,
                          ),
                        ],
                      ),
                    ),
                  ),

                  //  Expandable FAQ Questions
                  if (_expandedSections[section]!)
                    ..._faqData[section]!.map((faq) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  faq["expanded"] = faq["expanded"] == "true"
                                      ? "false"
                                      : "true";
                                });
                              },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        faq["question"]!,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      faq["expanded"] == "true"
                                          ? Icons.expand_less
                                          : Icons.expand_more,
                                      color: Colors.black54,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (faq["expanded"] == "true")
                              Container(
                                margin: const EdgeInsets.only(top: 5, left: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  faq["answer"]!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.surface,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  const SizedBox(height: 25),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

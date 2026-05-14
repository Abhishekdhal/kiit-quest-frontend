import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DisclaimerPage extends StatelessWidget {
  const DisclaimerPage({super.key});

  Future<void> _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'kiitquest@gmail.com',
      queryParameters: {
        'subject': 'Inquiry regarding KIIT QUEST Disclaimer',
        'body': 'Hi KIIT Quest Team,\n\nI have a query regarding the disclaimer...'
      },
    );

    final String url = emailLaunchUri.toString().replaceAll('+', '%20');

    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint("Could not launch email: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Disclaimer"),
        backgroundColor: const Color(0xFF3949AB),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          color: const Color(0xFFF5F5F5),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.orange.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange,
                      size: 32,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Important Disclaimer",
                        style: TextStyle(
                          color: Color(0xFF3949AB),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: Color(0xFF424242),
                          fontSize: 15.5,
                          height: 1.7,
                          letterSpacing: 0.2,
                        ),
                        children: [
                          const TextSpan(text: "KIIT Quest is an "),
                          const TextSpan(
                            text: "independent student-run initiative ",
                            style: TextStyle(
                              color: Color(0xFF3949AB),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const TextSpan(text: "developed by "),
                          const TextSpan(
                            text: "Abhishek Dhal",
                            style: TextStyle(
                              color: Color(0xFF3949AB),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const TextSpan(text: " and is "),
                          const TextSpan(
                            text: "not officially affiliated",
                            style: TextStyle(
                              color: Color(0xFF3949AB),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const TextSpan(text: " with KIIT University."),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8EAF6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF3949AB).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.people_outline,
                            color: Color(0xFF3949AB),
                            size: 24,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "We are students serving fellow students",
                              style: TextStyle(
                                color: Color(0xFF3949AB),
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "All academic assistance is meant to supplement learning, not replace it. ",
                      style: TextStyle(
                        color: Color(0xFF424242),
                        fontSize: 15.5,
                        height: 1.7,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        "Use responsibly!",
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "The university name and logos are used for identification purposes only.",
                      style: TextStyle(
                        color: Color(0xFF757575),
                        fontSize: 14.5,
                        height: 1.6,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: const Color(0xFF3949AB).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.mail_outline,
                          color: Color(0xFF3949AB),
                          size: 24,
                        ),
                        SizedBox(width: 12),
                        Text(
                          "Need Help?",
                          style: TextStyle(
                            color: Color(0xFF3949AB),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "For queries, contact:",
                      style: TextStyle(color: Color(0xFF757575), fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _launchEmail,
                      child: const Text(
                        "kiitquest@gmail.com",
                        style: TextStyle(
                          color: Color(0xFF3949AB),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

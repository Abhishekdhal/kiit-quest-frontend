import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  Future<void> _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'kiitquest@gmail.com',
      queryParameters: {
        'subject': 'Query Regarding KIIT QUEST Privacy Policy',
        'body': 'Hi KIIT Quest Team,\n\nI have a question about the privacy policy...'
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
      backgroundColor: const Color(0xFFf5f5f5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1a237e)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Privacy Policy',
          style: TextStyle(
            color: Color(0xFF1a237e),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildEffectiveDate(),
            const SizedBox(height: 16),
            _buildIntroduction(),
            const SizedBox(height: 24),

            _buildSection(
              '1. Purpose and Data Minimization',
              'KIIT Quest is an educational platform designed for students. We follow a strict data minimization policy, collecting only the information necessary to provide tailored academic resources and secure account access.',
            ),

            const SizedBox(height: 20),
            _buildSection(
              '2. Information We Collect',
              'To create an account and provide relevant study materials, we collect the following information:',
              children: [
                _buildBulletPoint(
                  'Personal Identifiers:',
                  'Full Name, Phone Number, and KIIT Email address.',
                ),
                _buildBulletPoint(
                  'Academic Profile:',
                  'Your School/Department, Engineering Branch, and current Semester.',
                ),
                _buildBulletPoint(
                  'Authentication:',
                  'User-defined passwords, which are encrypted and never stored in plain text.',
                ),
              ],
            ),

            const SizedBox(height: 20),
            _buildSection(
              '3. Data Usage & Storage',
              'Your data is used to provide curriculum-specific content (PYQs and notes).',
              children: [
                _buildBulletPoint(
                  'Database:',
                  'All profile information is stored securely in MongoDB.',
                ),
                _buildBulletPoint(
                  'Google Drive API:',
                  'Used strictly to fetch educational PDFs. We do not access your personal files or private storage.',
                ),
              ],
            ),

            const SizedBox(height: 20),
            _buildSection(
              '4. Security Measures',
              'We prioritize the safety of your information. All communication between the app and our servers is encrypted via HTTPS/TLS protocols. We do not sell or share your personal data with third-party advertisers.',
            ),

            const SizedBox(height: 20),
            _buildSection(
              '5. Permanent Data Deletion',
              'We grant you full control over your personal information. You can permanently delete your account at any time.',
              children: [
                const SizedBox(height: 8),
                const Text(
                  'How to Delete:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const Text(
                  'Navigate to Profile > Delete Account. Upon confirmation, your Name, Phone Number, Email, and all Academic details are immediately and permanently wiped from our MongoDB servers.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Note: This action is irreversible and all saved progress will be lost.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            _buildSection(
              '6. Children\'s Privacy',
              'Our services are intended for college students. We do not knowingly collect information from children under the age of 13.',
            ),

            const SizedBox(height: 24),
            _buildContactSection(),
            const SizedBox(height: 32),
            _buildFooter(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Text(
      'Privacy Policy: KIIT Quest',
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1a237e),
      ),
    );
  }

  Widget _buildEffectiveDate() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFe8eaf6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today, size: 16, color: Color(0xFF5e35b1)),
          SizedBox(width: 8),
          Text(
            'Effective Date: January 1, 2026',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF5e35b1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroduction() {
    return const Text(
      'This Privacy Policy describes how Abhishek Dhal ("we," "us," or "our") manages user information for the KIIT Quest mobile application. By using this app, you agree to the collection and use of information in accordance with this policy.',
      style: TextStyle(fontSize: 15, color: Colors.black87, height: 1.6),
    );
  }

  Widget _buildSection(String title, String content, {List<Widget>? children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(50),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2980b9),
            ),
          ),
          if (content.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              content,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
                height: 1.6,
              ),
            ),
          ],
          if (children != null) ...[const SizedBox(height: 12), ...children],
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: Color(0xFF5e35b1)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                  height: 1.5,
                ),
                children: [
                  TextSpan(
                    text: '$title ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: content),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFf9f9f9),
        borderRadius: BorderRadius.circular(16),
        border: const Border(
          left: BorderSide(color: Color(0xFF2980b9), width: 5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '7. Contact Us',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2980b9),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'For any questions regarding your data or this policy, please contact:',
            style: TextStyle(fontSize: 15, color: Colors.black87),
          ),
          const SizedBox(height: 12),
          _buildContactInfo('Developer:', 'Abhishek Dhal'),
          const SizedBox(height: 6),
          _buildContactInfo('Email:', 'kiitquest@gmail.com', isEmail: true),
        ],
      ),
    );
  }

  Widget _buildContactInfo(String label, String value, {bool isEmail = false}) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: isEmail ? _launchEmail : null,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 15,
              color: isEmail ? const Color(0xFF2980b9) : Colors.black87,
              decoration: isEmail ? TextDecoration.underline : null,
              fontWeight: isEmail ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return const Center(
      child: Text(
        '© 2026 Abhishek Dhal. All rights reserved.',
        style: TextStyle(fontSize: 13, color: Color(0xFF7f8c8d)),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String appVersion = "Loading...";
  bool notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
  }

  void _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      appVersion = '${info.version}+${info.buildNumber}';
    });
  }

  void _launchPrivacyPolicy() async {
    final uri = Uri.parse("https://example.com/privacy");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _launchTermsOfService() async {
    final uri = Uri.parse("https://example.com/terms");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _launchFeedbackEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'developer@spotly.app',
      query: 'subject=App Feedback&body=Hi, I have some feedback about Spotly...',
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  void _clearCache() {
    // Example only: You could clear SharedPreferences, image cache, etc.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Cache cleared")),
    );
  }

  void _deleteAccount() async {
    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Account"),
        content: const Text("This will permanently remove your account."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Call Firebase delete logic here
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Account deleted")),
              );
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: ['English', 'Swahili', 'French'].map((lang) {
            return ListTile(
              title: Text(lang),
              onTap: () {
                Navigator.pop(context);
                // Implement locale switching if needed
              },
            );
          }).toList(),
        );
      },
    );
  }

  void _showThemePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: ['System Default', 'Light Mode', 'Dark Mode'].map((mode) {
            return ListTile(
              title: Text(mode),
              onTap: () {
                Navigator.pop(context);
                // Apply the selected theme using Provider or shared settings
              },
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionCard([
            _buildSettingItem(
              icon: Icons.person,
              title: 'Edit Profile',
              onTap: () => Navigator.pushNamed(context, '/edit-profile'),
            ),
            _buildSettingItem(
              icon: Icons.lock_outline,
              title: 'Change Password',
              onTap: () => Navigator.pushNamed(context, '/change-password'),
            ),
          ]),
          _buildSectionCard([
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              secondary: const Icon(Icons.notifications_active_outlined),
              title: Text('Notifications', style: GoogleFonts.poppins(fontSize: 18)),
              value: notificationsEnabled,
              onChanged: (value) {
                setState(() => notificationsEnabled = value);
              },
            ),
            _buildSettingItem(
              icon: Icons.language,
              title: 'Language',
              onTap: _showLanguagePicker,
            ),
            _buildSettingItem(
              icon: Icons.palette_outlined,
              title: 'Theme',
              onTap: _showThemePicker,
            ),
          ]),
          _buildSectionCard([
            _buildSettingItem(
              icon: Icons.feedback_outlined,
              title: 'Send Feedback',
              onTap: _launchFeedbackEmail,
            ),
            _buildSettingItem(
              icon: Icons.delete_sweep_outlined,
              title: 'Clear Cache',
              onTap: _clearCache,
            ),
            _buildSettingItem(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              onTap: _launchPrivacyPolicy,
            ),
            _buildSettingItem(
              icon: Icons.description_outlined,
              title: 'Terms of Service',
              onTap: _launchTermsOfService,
            ),
            _buildSettingItem(
              icon: Icons.delete_forever,
              title: 'Delete Account',
              iconColor: Colors.red,
              onTap: _deleteAccount,
            ),
          ]),
          _buildSectionCard([
            _buildSettingItem(
              icon: Icons.logout,
              title: 'Logout',
              iconColor: Colors.red,
              onTap: () => Navigator.pushReplacementNamed(context, '/auth'),
            ),
          ]),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'App Version: $appVersion',
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      leading: Icon(icon, color: iconColor ?? Colors.blue[700], size: 28),
      title: Text(title, style: GoogleFonts.poppins(fontSize: 18)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildSectionCard(List<Widget> children) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(children: children),
    );
  }
}

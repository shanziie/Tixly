import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailAlerts = true;
  String _selectedLanguage = 'English (US)';
  
  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _pushNotifications = prefs.getBool('push_notifications') ?? true;
      _emailAlerts = prefs.getBool('email_alerts') ?? true;
      _selectedLanguage = prefs.getString('language') ?? 'English (US)';
    });
  }

  Future<void> _savePreference(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final textColor = isDark ? Colors.white : AppTheme.darkText;

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: textColor),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        children: [
          // 1. Appearance
          _buildSectionHeader('Appearance', textColor),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Toggle global dark theme'),
                  secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: AppTheme.primaryColor),
                  value: isDark,
                  activeTrackColor: AppTheme.primaryColor,
                  onChanged: (val) {
                    ref.read(themeProvider.notifier).toggleTheme(val);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 2. Notifications
          _buildSectionHeader('Notifications', textColor),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Push Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Receive alerts on your device'),
                  secondary: const Icon(Icons.notifications_active_outlined, color: AppTheme.primaryColor),
                  value: _pushNotifications,
                  activeTrackColor: AppTheme.primaryColor,
                  onChanged: (val) {
                    setState(() => _pushNotifications = val);
                    _savePreference('push_notifications', val);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Email Alerts', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Receive updates via email'),
                  secondary: const Icon(Icons.email_outlined, color: AppTheme.primaryColor),
                  value: _emailAlerts,
                  activeTrackColor: AppTheme.primaryColor,
                  onChanged: (val) {
                    setState(() => _emailAlerts = val);
                    _savePreference('email_alerts', val);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 3. Language
          _buildSectionHeader('Language & Region', textColor),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language, color: AppTheme.primaryColor),
              title: const Text('Language', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(_selectedLanguage),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                _showLanguagePicker();
              },
            ),
          ),
          const SizedBox(height: 32),

          // 4. About
          const Center(
            child: Text(
              'Tixly v1.0.0\nDeveloped for Universitas Airlangga',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker() {
    final langs = ['English (US)', 'Bahasa Indonesia'];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: langs.map((lang) {
              return ListTile(
                title: Text(lang, style: const TextStyle(fontWeight: FontWeight.bold)),
                trailing: _selectedLanguage == lang ? const Icon(Icons.check, color: AppTheme.primaryColor) : null,
                onTap: () {
                  setState(() => _selectedLanguage = lang);
                  _savePreference('language', lang);
                  Navigator.pop(ctx);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: textColor.withValues(alpha: 0.8),
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../../features/favorites/presentation/screens/favorites_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/about/presentation/screens/about_screen.dart';
import '../../features/donate/presentation/screens/donate_screen.dart';
import '../../features/contact/presentation/screens/contact_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkBgGradient
                : AppColors.lightBgGradient,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                child: Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (rect) =>
                          const LinearGradient(colors: AppColors.globeGradient).createShader(rect),
                      child: const Icon(Icons.public_rounded, size: 40, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('WorldVerse', style: Theme.of(context).textTheme.titleLarge),
                        Text('The Entire World In Your Hands',
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ],
                ),
              ),
              _tile(context, Icons.search_rounded, 'Search', () => _push(context, const SearchScreen())),
              _tile(context, Icons.favorite_rounded, 'Favorites', () => _push(context, const FavoritesScreen())),
              const Divider(),
              _tile(context, Icons.settings_rounded, 'Settings', () => _push(context, const SettingsScreen())),
              _tile(context, Icons.favorite_border_rounded, 'Donate', () => _push(context, const DonateScreen())),
              _tile(context, Icons.mail_outline_rounded, 'Contact Us', () => _push(context, const ContactScreen())),
              _tile(context, Icons.info_outline_rounded, 'About', () => _push(context, const AboutScreen())),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: onTap,
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}

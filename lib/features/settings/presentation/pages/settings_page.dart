import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:retro_arcade_collection/features/settings/presentation/pages/licenses_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  final List<_SettingsTab> _tabs = [
    _SettingsTab(title: 'ABOUT', icon: Icons.info_outline),
    _SettingsTab(title: 'PRIVACY', icon: Icons.privacy_tip_outlined),
    _SettingsTab(title: 'DEVELOPER', icon: Icons.code),
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [

            _buildTopBar(),

            _buildTitle(),

            const SizedBox(height: 24),

            _buildTabBar(),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildAboutTab(),
                  _buildPrivacyTab(),
                  _buildDeveloperTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          _buildRetroButton(
            icon: Icons.arrow_back,
            onPressed: () => context.go('/'),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildRetroButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        splashColor: const Color(0xFFB85C38).withOpacity(0.3),
        highlightColor: const Color(0xFFB85C38).withOpacity(0.1),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFF636363),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            icon,
            color: const Color(0xFFB0B0B0),
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFFD700),
          Color(0xFFB85C38),
        ],
      ).createShader(bounds),
      child: const Text(
        'SETTINGS',
        style: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          fontFamily: 'monospace',
          letterSpacing: 6,
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFF636363),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: false,
        indicator: BoxDecoration(
          color: const Color(0xFFB85C38).withOpacity(0.3),
          borderRadius: BorderRadius.circular(6),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelPadding: EdgeInsets.zero,
        labelColor: const Color(0xFFFFD700),
        unselectedLabelColor: const Color(0xFF808080),
        labelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
          letterSpacing: 0.5,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.normal,
          fontFamily: 'monospace',
          letterSpacing: 0.5,
        ),
        tabs: _tabs.map((tab) {
          return Tab(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(tab.icon, size: 14),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      tab.title,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAboutTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('RETRO ARCADE COLLECTION'),
          const SizedBox(height: 16),
          _buildRetroTextBox(
            'Welcome to Retro Arcade Collection!\n\n'
            'Relive the golden age of gaming with our collection of classic arcade games, '
            'faithfully recreated for modern devices.\n\n'
            'This app was developed as a tribute to the classic arcade games '
            'that defined a generation of gamers.\n\n'
            'Games:\n'
            '• Classic block-stacking puzzle\n'
            '• Classic tank combat game\n\n'
            'Features:\n'
            '• Retro pixel graphics\n'
            '• Authentic sound effects\n'
            '• Local leaderboard\n'
            '• Haptic feedback\n'
            '• Offline gameplay\n\n'
            'Developer: UzorGame\n'
            'Version: 1.0.4+4',
          ),
          const SizedBox(height: 24),

          _buildRetroLinkButton(
            title: 'LICENSE',
            icon: Icons.description_outlined,
            onPressed: () => context.push('/licenses'),
          ),
          
          const SizedBox(height: 24),
          _buildDecorativeBricks(),
        ],
      ),
    );
  }

  Widget _buildPrivacyTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('PRIVACY POLICY'),
          const SizedBox(height: 16),
          _buildRetroTextBox(
            'Privacy — Retro Arcade\n\n'
            'Developer: UzorGame\n\n'
            '1. No Data Collection.\n\n'
            'The Retro Arcade app does not collect, transmit, or process any of your personal data. We use no ads, no external analytics, and require no user accounts.\n\n'
            '2. Local Storage.\n\n'
            'All game progress, high scores, and settings are stored **exclusively locally on your device**. We do not access this data or use external servers. Uninstalling the app permanently deletes this local data.\n\n'
            '3. Permissions.\n\n'
            'The app does not request or use sensitive permissions (such as access to contacts, camera, or precise location).\n\n'
            'For the full version of the Privacy Policy, please visit the official website of the application.',
          ),
          const SizedBox(height: 24),

          _buildRetroLinkButton(
            title: 'PRIVACY POLICY',
            icon: Icons.privacy_tip_outlined,
            onPressed: () => _launchUrl('https://uzorgame.github.io/privacy-policy-retro-arcade'),
          ),
          
          const SizedBox(height: 24),
          _buildDecorativeBricks(),
        ],
      ),
    );
  }

  Widget _buildDeveloperTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('DEVELOPER'),
          const SizedBox(height: 16),
          _buildRetroTextBox(
            'Made by a one-man indie developer who codes games out of pure interest and stubborn enthusiasm.\n\n'
            'No corporate nonsense — just retro vibes, clean mechanics, and a personal hobby turned into real apps.',
          ),
          const SizedBox(height: 24),

          _buildRetroLinkButton(
            title: 'VISIT WEBSITE',
            icon: Icons.language,
            onPressed: () => _launchUrl('https://uzorgame.github.io/'),
          ),
          
          const SizedBox(height: 24),
          _buildDecorativeBricks(),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Image.asset(
            'assets/retro_tanks/sprites/flag.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.star,
                color: Color(0xFFFFD700),
                size: 20,
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
              letterSpacing: 2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRetroTextBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: Border.all(
          color: const Color(0xFF636363),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFB0B0B0),
          fontSize: 14,
          fontFamily: 'monospace',
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildRetroLinkButton({
    required String title,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        splashColor: const Color(0xFFB85C38).withOpacity(0.3),
        highlightColor: const Color(0xFFB85C38).withOpacity(0.1),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFFB85C38),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: const Color(0xFFB85C38),
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFFB85C38),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDecorativeBricks() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(6, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: SizedBox(
              width: 20,
              height: 20,
              child: Image.asset(
                'assets/retro_tanks/sprites/brick.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.none,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFF8B4513),
                  );
                },
              ),
            ),
          );
        }),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {

      try {
        await launchUrl(uri);
      } catch (e2) {
        debugPrint('Could not launch $url');
      }
    }
  }
}

class _SettingsTab {
  final String title;
  final IconData icon;

  _SettingsTab({required this.title, required this.icon});
}

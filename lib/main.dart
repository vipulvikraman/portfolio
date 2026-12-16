// ignore_for_file: deprecated_member_use

import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const PortfolioApp());
}

// =====================================================
// COLORS
// =====================================================

class AppColors {
  static const background = Color(0xFF0B1120);
  static const surface = Color(0xFF111C30);
  static const card = Color(0xFF16243B);
  static const primary = Color(0xFF3B82F6);
  static const secondary = Color(0xFF60A5FA);
  static const white = Color(0xFFF8FAFC);
  static const grey = Color(0xFF94A3B8);
  static const border = Color(0xFF263750);
}

// =====================================================
// MAIN APP
// =====================================================

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vipul Vikraman | Portfolio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
        ),
        useMaterial3: true,
      ),
      home: const PortfolioHome(),
    );
  }
}

// =====================================================
// PORTFOLIO HOME
// =====================================================

class PortfolioHome extends StatefulWidget {
  const PortfolioHome({super.key});

  @override
  State<PortfolioHome> createState() => _PortfolioHomeState();
}

class _PortfolioHomeState extends State<PortfolioHome>
     with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();

  // Hero animation
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Background animation
  late AnimationController _backgroundController;

  // Opening animation visibility
  bool _showIntro = true;

  // Navigation section keys
  final List<GlobalKey> _sectionKeys = List.generate(6, (_) => GlobalKey());

  final List<String> menuItems = [
    'Home',
    'About',
    'Skills',
    'Experience',
    'Projects',
    'Contact',
  ];


@override
void initState() {
  super.initState();

  // 1. Hero animation controller
  _animationController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  _fadeAnimation = CurvedAnimation(
    parent: _animationController,
    curve: Curves.easeIn,
  );

  _slideAnimation = Tween<Offset>(
    begin: const Offset(0, 0.15),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ),
  );

  // 2. Background animation starts immediately
  _backgroundController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  // 3. Keep opening screen visible for 2.4 seconds
  Future.delayed(const Duration(milliseconds: 5500), () {
  if (!mounted) return;

  setState(() {
    _showIntro = false;
  });

  Future.delayed(const Duration(milliseconds: 800), () {
    if (!mounted) return;
    _animationController.forward();
  });
});
}


  @override
  void dispose() {
    _scrollController.dispose();
    _animationController.dispose();
    _backgroundController.dispose();

    super.dispose();
  }

  // ===================================================
  // NAVIGATION
  // ===================================================

  void navigateTo(int index) {
    final targetContext = _sectionKeys[index].currentContext;

    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOut,
        alignment: 0,
      );
    }
  }

  Future<void> openLink(String url) async {
    final uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.platformDefault)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open this link.')),
        );
      }
    }
  }

  Future<void> downloadResume() async {
  final uri = Uri.base.resolve(
    'assets/assets/documents/resume.pdf',
  );

  final opened = await launchUrl(
    uri,
    webOnlyWindowName: '_blank',
  );

  if (!opened) {
    debugPrint('Could not open resume: $uri');
  }
}

  // ===================================================
  // BUILD
  // ===================================================

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;

        return Scaffold(
          body: Stack(
            children: [
              // Animated background
              Positioned.fill(
                child: RepaintBoundary(
                  child: AnimatedBackground(animation: _backgroundController),
                ),
              ),

              // Main portfolio content
              Column(
                children: [
                  buildNavbar(isMobile),

                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      child: Column(
                        children: [
                          Container(
                            key: _sectionKeys[0],
                            child: buildHero(isMobile),
                          ),

                          Container(
                            key: _sectionKeys[1],
                            child: buildAbout(isMobile),
                          ),

                          Container(key: _sectionKeys[2], child: buildSkills()),

                          Container(
                            key: _sectionKeys[3],
                            child: buildExperience(),
                          ),

                          Container(
                            key: _sectionKeys[4],
                            child: buildProjects(),
                          ),

                          Container(
                            key: _sectionKeys[5],
                            child: buildContact(),
                          ),

                          buildFooter(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Opening animation overlay
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: !_showIntro,
                  child: AnimatedOpacity(
                    opacity: _showIntro ? 1 : 0,
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeInOut,
                    child: const OpeningAnimation(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ===================================================
  // NAVBAR
  // ===================================================

  Widget buildNavbar(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 75,
        vertical: 15,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'VV.',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),

          if (!isMobile)
            Row(
              children: List.generate(
                menuItems.length,
                (index) => TextButton(
                  onPressed: () => navigateTo(index),
                  child: Text(
                    menuItems[index],
                    style: const TextStyle(color: AppColors.grey, fontSize: 14),
                  ),
                ),
              ),
            )
          else
            PopupMenuButton<int>(
              icon: const Icon(Icons.menu, color: AppColors.white, size: 28),
              color: AppColors.surface,
              onSelected: navigateTo,
              itemBuilder: (context) {
                return List.generate(
                  menuItems.length,
                  (index) => PopupMenuItem<int>(
                    value: index,
                    child: Text(menuItems[index]),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // ===================================================
  // HERO SECTION
  // ===================================================

  Widget buildHero(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 25 : 90,
        vertical: isMobile ? 65 : 110,
      ),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heroContent(isMobile),
                    const SizedBox(height: 45),
                    profileImage(),
                  ],
                )
              : Row(
                  children: [
                    Expanded(flex: 3, child: heroContent(isMobile)),
                    const SizedBox(width: 60),
                    Expanded(flex: 2, child: profileImage()),
                  ],
                ),
        ),
      ),
    );
  }

  Widget heroContent(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'HELLO, I AM',
          style: TextStyle(
            color: AppColors.secondary,
            fontSize: 15,
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 20),

        Text(
          'Vipul Vikraman',
          style: TextStyle(
            fontSize: isMobile ? 38 : 55,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),

        const SizedBox(height: 12),

        AnimatedTypingText(
  fontSize: isMobile ? 21.0 : 30.0,
),

        const SizedBox(height: 25),

        const Text(
          'I build innovative software solutions, '
          'mobile applications and intelligent systems. '
          'Passionate about technology, problem solving '
          'and turning ideas into reality.',
          style: TextStyle(color: AppColors.grey, fontSize: 16, height: 1.8),
        ),

        const SizedBox(height: 30),

        Wrap(
          spacing: 15,
          runSpacing: 12,
          children: [
            ElevatedButton(
              onPressed: () => navigateTo(4),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 18,
                ),
              ),
              child: const Text('View Projects'),
            ),

            OutlinedButton(
              onPressed: downloadResume,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 18,
                ),
              ),
              child: const Text('Download Resume'),
            ),
          ],
        ),

        const SizedBox(height: 30),

        Row(
          children: [
            socialButton(Icons.code, 'https://github.com/vipulvikraman'),
            const SizedBox(width: 15),
            socialButton(
              Icons.business,
              'https://www.linkedin.com/in/vipul-vikraman-472592241',
            ),
            const SizedBox(width: 15),
            socialButton(Icons.email_outlined, 'mailto:vipulvikraman96@gmail.com'),
          ],
        ),
      ],
    );
  }

  // ===================================================
  // PROFILE IMAGE
  // ===================================================

  Widget profileImage() {
    return Center(
      child: Container(
        width: 270,
        height: 300,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: AppColors.primary, width: 2),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.2),
              blurRadius: 35,
              spreadRadius: 5,
            ),
          ],
        ),
        child: ClipRRect(
  borderRadius: BorderRadius.circular(23),
  child: Image.asset(
    'assets/images/profile.png',
    width: 280,
    height: 320,
    fit: BoxFit.cover,
    alignment: Alignment.center,
    errorBuilder: (context, error, stackTrace) {
      debugPrint('Profile image error: $error');

      return Container(
        width: 280,
        height: 320,
        color: AppColors.card,
        child: const Icon(
          Icons.person,
          size: 100,
          color: Colors.white,
        ),
      );
    },
  ),
),
      ),
    );
  }

  // ===================================================
  // SOCIAL BUTTON
  // ===================================================

  Widget socialButton(IconData icon, String url) {
    return InkWell(
      onTap: () => openLink(url),
      borderRadius: BorderRadius.circular(50),
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: AppColors.secondary, size: 21),
      ),
    );
  }

  // ===================================================
  // ABOUT
  // ===================================================

  Widget buildAbout(bool isMobile) {
    return section(
      title: 'About Me',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'I am a Software Engineer with a Master\'s degree in VLSI and Embedded Systems and a Bachelor\'s degree in Electrical and Electronics Engineering. '
            'My primary focus is software development, particularly Flutter application development, backend integration and real-time communication. '
            'I have worked with Flutter, Dart, Python, Node.js, Firebase, Supabase and PostgreSQL. I also have an engineering background '
            'in embedded systems and IoT, which helps me approach software development with a broader understanding of hardware and system integration.',
            style: TextStyle(fontSize: 17, height: 1.8, color: AppColors.grey),
          ),

          const SizedBox(height: 18),

          const Text(
            'My interests include mobile application '
            'development, embedded systems, IoT, real-time '
            'communication and backend development. '
            'I enjoy learning new technologies and '
            'building practical solutions.',
            style: TextStyle(fontSize: 16, height: 1.8, color: AppColors.grey),
          ),

          const SizedBox(height: 30),

          Wrap(
            spacing: 15,
            runSpacing: 15,
            children: [
              infoCard('Education', 'B.Tech & M.Tech', icon: Icons.school),
              infoCard('Specialization', 'VLSI & Embedded Systems', icon: Icons.memory),
              infoCard('Current Focus', 'Mobile Application Development', icon: Icons.phone_android),
            ],
          ),
        ],
      ),
    );
  }

  Widget infoCard(String title, String value, {IconData? icon}) {
    return Container(
      width: 190,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: AppColors.grey, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (icon != null)
            Icon(
              icon,
              color: AppColors.secondary,
              size: 20,
            ),
        ],
      ),
    );
  }

  // ===================================================
  // SKILLS
  // ===================================================

  Widget buildSkills() {
    final skillGroups = {
      'Programming': ['Dart', 'Python', 'C', 'C++'],
      'Development': ['Flutter', 'Node.js', 'REST API', 'Git', 'VS Code'],
      'Database & Communication': [
        'Firebase',
        'Supabase',
        'PostgreSQL',
        'MQTT',
        'WebSocket',
      ],
      'Engineering': [
        'Embedded Systems',
        'VLSI',
        'Arduino IDE',
        'EasyEDA',
        'IoT',
      ],
    };

    return section(
      title: 'Technical Skills',
      child: Column(
        children: skillGroups.entries.map((group) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.key,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: group.value.map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        skill,
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ===================================================
  // EXPERIENCE AND EDUCATION
  // ===================================================

  Widget buildExperience() {
    final experiences = [
      {
        'title': 'OS Engineer',
        'company': 'ETG Group, C-DAC Trivandrum',
        'description':
    'Working on software engineering, real-time communication, '
    'MQTT-based location sharing, and vehicle tracking '
    'integration for the ERSS 112 application.',
      },
      {
  'title': 'M.Tech Intern',
  'company': 'ETG Group, C-DAC Trivandrum',
  'description':
      'Designed and developed a Flutter-based mobile application for smart canteen management using RFID technology.'
      'Implemented RFID card-based transactions to record food purchases, including tea, snacks, and lunch. '
      'Developed offline data storage and synchronization across multiple mobile devices. Integrated a Python-based desktop '
      'application for generating transaction reports and managing canteen records.',
      
},
    ];

    return section(
      title: 'Experience & Education',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...experiences.map((item) {
            return timelineCard(
              item['title']!,
              item['company']!,
              item['description']!,
            );
          }),

          timelineCard(
            'M.Tech',
            'VLSI and Embedded Systems',
            'My M.Tech dissertation was titled "Reconfigurable and Adaptive Environmental Monitoring System Using VEGA Processor." '
                'The project involved the VEGA ET1031 microprocessor, interfacing sensors such as DHT11, HC-SR04, MQ135 and '
                'BMP180, and wireless communication using LoRa and ESP8266. I also worked on IoT-based environmental data '
                'monitoring using Adafruit IO.',
          ),

          timelineCard(
            'B.Tech',
            'Electrical and Electronics Engineering',
            'Undergraduate engineering education.',
          ),
        ],
      ),
    );
  }

  Widget timelineCard(String title, String subtitle, String description) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.secondary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            description,
            style: const TextStyle(color: AppColors.grey, height: 1.6),
          ),
        ],
      ),
    );
  }

  // ===================================================
  // PROJECTS
  // ===================================================

  Widget buildProjects() {
    final projects = [
      // {
      //   'name': 'Samrudhi Fresh Hub',
      //   'description':
      //       'Fish shop ordering application with OTP '
      //       'authentication, product catalogue, cart, '
      //       'checkout and payment integration.',
      //   'tech': 'Flutter | Firebase | Supabase',
      //   'icon': Icons.shopping_basket,
      // },
      // {
      //   'name': 'TrendIQ',
      //   'description':
      //       'Market trend analysis application with '
      //       'market simulation, technical indicators '
      //       'and real-time candle generation.',
      //   'tech': 'Flutter | Node.js | PostgreSQL',
      //   'icon': Icons.trending_up,
      // },
      
      {
        'name': 'Smart Canteen System',
        'description':
            'RFID-based smart canteen application '
            'with mobile card reading and transaction '
            'report generation.',
        'tech': 'Python | RFID | Flutter',
        'icon': Icons.restaurant,
      },
      {
        'name': 'Environmental Monitoring',
        'description':
            'Environmental monitoring system using '
            'VEGA processor, sensors, LoRa and Wi-Fi.',
        'tech': 'VEGA | Embedded C | LoRa',
        'icon': Icons.sensors,
      },
    ];

    return section(
      title: 'Featured Projects',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth > 850 ? 2 : 1;

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: projects.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              mainAxisExtent: 225,
            ),
            itemBuilder: (context, index) {
              final project = projects[index];

              return Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      project['icon'] as IconData,
                      color: AppColors.secondary,
                      size: 32,
                    ),

                    const SizedBox(height: 15),

                    Text(
                      project['name'] as String,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 19,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Expanded(
                      child: Text(
                        project['description'] as String,
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ),

                    Text(
                      project['tech'] as String,
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ===================================================
  // CONTACT
  // ===================================================

  Widget buildContact() {
    return section(
      title: 'Get In Touch',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(35),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            const Text(
              'Let us build something amazing together!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              'Feel free to contact me for opportunities, '
              'collaborations or technical discussions.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.grey, height: 1.7),
            ),

            const SizedBox(height: 25),

            ElevatedButton.icon(
              onPressed: () {
                openLink('mailto:vipulvikraman96@gmail.com');
              },
              icon: const Icon(Icons.email),
              label: const Text('Send Email'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================================================
  // FOOTER
  // ===================================================

  Widget buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: const Text(
        '© 2026 Vipul Vikraman. All rights reserved.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.grey, fontSize: 13),
      ),
    );
  }

  // ===================================================
  // REUSABLE SECTION
  // ===================================================

  Widget section({required String title, required Widget child}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 24 : 70,
            vertical: 60,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    width: 65,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),

                  const SizedBox(height: 30),

                  child,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}


class OpeningAnimation extends StatefulWidget {
  const OpeningAnimation({super.key});

  @override
  State<OpeningAnimation> createState() =>
      _OpeningAnimationState();
}

class _OpeningAnimationState extends State<OpeningAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _controller.value;

        final logoOpacity = Curves.easeIn.transform(
          ((progress - 0.55) / 0.15).clamp(0.0, 1.0),
        );

        final nameOpacity = Curves.easeIn.transform(
          ((progress - 0.68) / 0.15).clamp(0.0, 1.0),
        );

        return Container(
          width: double.infinity,
          height: double.infinity,
          color: const Color(0xFF080F1D),
          child: 
Stack(
  children: [
    // Full-screen background
    Positioned.fill(
      child: CustomPaint(
        painter: ReactorBackgroundPainter(),
      ),
    ),

    // Technical grid overlay
    Positioned.fill(
      child: CustomPaint(
        painter: HudGridPainter(),
      ),
    ),

    // Top status
    const Positioned(
      top: 45,
      left: 30,
      right: 30,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'V.V // SYSTEM',
            style: TextStyle(
              color: Color(0xFF42C5FF),
              letterSpacing: 3,
              fontSize: 12,
            ),
          ),
          Text(
            'SYSTEM INITIALIZING',
            style: TextStyle(
              color: Colors.white70,
              letterSpacing: 2,
              fontSize: 10,
            ),
          ),
        ],
      ),
    ),

    // // Left technical information
    // Positioned(
    //   left: 25,
    //   top: MediaQuery.of(context).size.height * 0.38,
    //   child: const HudInfo(
    //     title: 'CORE POWER',
    //     value: '100%',
    //   ),
    // ),

    // // Right technical information
    // Positioned(
    //   right: 25,
    //   top: MediaQuery.of(context).size.height * 0.38,
    //   child: const HudInfo(
    //     title: 'SYSTEM',
    //     value: 'ONLINE',
    //   ),
    // ),

    // Arc Reactor
    Align(
      alignment: const Alignment(0, -0.15),
      child: SizedBox(
        width: 310,
        height: 310,
        child: CustomPaint(
          painter: OpeningReactorPainter(
            progress: progress,
          ),
        ),
      ),
    ),

    // VV logo
    Align(
      alignment: const Alignment(0, -0.15),
      child: Opacity(
        opacity: logoOpacity,
        child: const Text(
          'VV',
          style: TextStyle(
            color: Colors.white,
            fontSize: 55,
            fontWeight: FontWeight.bold,
            letterSpacing: 5,
          ),
        ),
      ),
    ),

    // Bottom identity
    Positioned(
      bottom: 90,
      left: 20,
      right: 20,
      child: Opacity(
        opacity: nameOpacity,
        child: Column(
          children: [
            const Text(
              'VIPUL VIKRAMAN',
              style: TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'SOFTWARE ENGINEER',
              style: TextStyle(
                color: Color(0xFF42C5FF),
                letterSpacing: 5,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 3,
                backgroundColor: Color(0xFF263750),
                valueColor: AlwaysStoppedAnimation(
                  Color(0xFF42C5FF),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  ],
)

        );
      },
    );
  }
}

// Background painter
class ReactorBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width / 2,
      size.height * 0.40,
    );

    canvas.drawCircle(
      center,
      230,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF087DFF).withOpacity(0.09),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: center,
            radius: 230,
          ),
        ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) =>
      false;
}

// Arc Reactor animation painter
class OpeningReactorPainter extends CustomPainter {
  final double progress;

  OpeningReactorPainter({
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final activation =
        Curves.easeOutCubic.transform(
      (progress / 0.45).clamp(0.0, 1.0),
    );

    final pulse = 0.85 +
        0.15 * math.sin(progress * math.pi * 8);

    final radius = 125.0;

    // Outer energy glow
    canvas.drawCircle(
      center,
      radius * 1.35,
      Paint()
        ..color = const Color(0xFF168BFF)
            .withOpacity(0.12 * activation * pulse)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          35,
        ),
    );

    // Main reactor rings
    _drawRing(
      canvas,
      center,
      radius,
      progress * math.pi * 2,
      3,
      activation,
    );

    _drawRing(
      canvas,
      center,
      radius * 0.82,
      -progress * math.pi * 3,
      4,
      activation,
    );

    _drawRing(
      canvas,
      center,
      radius * 0.62,
      progress * math.pi * 4,
      3,
      activation,
    );

    // Inner energy segments
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-progress * math.pi * 2);

    final segmentPaint = Paint()
      ..color = const Color(0xFF42CFFF)
          .withOpacity(activation)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;

      canvas.drawArc(
        Rect.fromCircle(
          center: Offset.zero,
          radius: radius * 0.48,
        ),
        angle + 0.12,
        0.30,
        false,
        segmentPaint,
      );
    }

    canvas.restore();

    // Central energy core
    canvas.drawCircle(
      center,
      radius * 0.35,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withOpacity(0.95 * activation),
            const Color(0xFF42CFFF)
                .withOpacity(0.8 * activation),
            const Color(0xFF087DFF)
                .withOpacity(0.3 * activation),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: center,
            radius: radius * 0.35,
          ),
        ),
    );

    // Bright center
    canvas.drawCircle(
      center,
      radius * 0.10 * pulse * activation,
      Paint()
        ..color = Colors.white.withOpacity(activation)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          12,
        ),
    );

    canvas.drawCircle(
      center,
      radius * 0.065 * activation,
      Paint()..color = Colors.white.withOpacity(activation),
    );
  }

  void _drawRing(
    Canvas canvas,
    Offset center,
    double radius,
    double rotation,
    double stroke,
    double activation,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    final ringPaint = Paint()
      ..color = const Color(0xFF42C5FF)
          .withOpacity(0.75 * activation)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawCircle(
      Offset.zero,
      radius,
      ringPaint,
    );

    // Mechanical ring markers
    final markerPaint = Paint()
      ..color = const Color(0xFF8BE5FF)
          .withOpacity(activation)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 16; i++) {
      final angle = i * math.pi / 8;

      final start = Offset(
        math.cos(angle) * (radius - 5),
        math.sin(angle) * (radius - 5),
      );

      final end = Offset(
        math.cos(angle) * (radius + 5),
        math.sin(angle) * (radius + 5),
      );

      canvas.drawLine(
        start,
        end,
        markerPaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant OpeningReactorPainter oldDelegate,
  ) {
    return oldDelegate.progress != progress;
  }
}


class AnimatedBackground extends StatelessWidget {
  final Animation<double> animation;

  const AnimatedBackground({super.key, required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: BackgroundPainter(progress: animation.value),
        );
      },
    );
  }
}

// =====================================================
// BACKGROUND PAINTER
// =====================================================

class BackgroundPainter extends CustomPainter {
  final double progress;

  BackgroundPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // Background color
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF0B1120),
    );

    // Moving gradient orbs
    _drawOrb(
      canvas,
      Offset(
        size.width * (0.15 + 0.04 * math.sin(progress * 2 * math.pi)),
        size.height * 0.25,
      ),
      size.width * 0.35,
      const Color(0xFF2563EB),
    );

    _drawOrb(
      canvas,
      Offset(
        size.width * (0.85 + 0.05 * math.cos(progress * 2 * math.pi)),
        size.height * 0.65,
      ),
      size.width * 0.30,
      const Color(0xFF1D4ED8),
    );

    _drawOrb(
      canvas,
      Offset(
        size.width * 0.50,
        size.height * (0.90 + 0.04 * math.sin(progress * 2 * math.pi)),
      ),
      size.width * 0.25,
      const Color(0xFF0EA5E9),
    );

    // Grid dots
    final gridPaint = Paint()
      ..color = const Color(0xFF60A5FA).withOpacity(0.09);

    const spacing = 45.0;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, gridPaint);
      }
    }

    // Floating particles
    for (int i = 0; i < 35; i++) {
      final x = (i * 137.5) % size.width;

      final baseY = (i * 79.3) % size.height;

      final movement = math.sin(progress * 2 * math.pi + i) * 25;

      final y = (baseY + movement) % size.height;

      final opacity =
          0.2 + 0.5 * (0.5 + 0.5 * math.sin(progress * 2 * math.pi + i));

      final particlePaint = Paint()
        ..color = const Color(0xFF60A5FA).withOpacity(opacity.clamp(0.0, 1.0));

      canvas.drawCircle(Offset(x, y), i % 3 == 0 ? 2.0 : 1.2, particlePaint);
    }
  }

  // ===================================================
  // GLOWING ORB
  // ===================================================

  void _drawOrb(Canvas canvas, Offset center, double radius, Color color) {
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withOpacity(0.16),
          color.withOpacity(0.07),
          color.withOpacity(0.0),
        ],
      ).createShader(rect);

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant BackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}


class AnimatedTypingText extends StatefulWidget {
  final double fontSize;

  const AnimatedTypingText({
    super.key,
    this.fontSize = 27.0,
  });

  @override
  State<AnimatedTypingText> createState() =>
      _AnimatedTypingTextState();
}

class _AnimatedTypingTextState extends State<AnimatedTypingText> {
  final List<String> titles = [
    'Software Engineer',
    'Flutter Developer',
  ];

  int titleIndex = 0;
  int characterIndex = 0;

  bool deleting = false;

  Timer? timer;

  @override
  void initState() {
    super.initState();
    startTyping();
  }

  void startTyping() {
    timer = Timer.periodic(
      const Duration(milliseconds: 100),
      (timer) {
        if (!mounted) return;

        final currentTitle = titles[titleIndex];

        setState(() {
          if (!deleting) {
            if (characterIndex < currentTitle.length) {
              characterIndex++;
            } else {
              deleting = true;

              timer.cancel();

              this.timer = Timer(
                const Duration(milliseconds: 1300),
                startTyping,
              );
            }
          } else {
            if (characterIndex > 0) {
              characterIndex--;
            } else {
              deleting = false;
              titleIndex = (titleIndex + 1) % titles.length;
            }
          }
        });
      },
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            titles[titleIndex].substring(0, characterIndex),
            style: TextStyle(
  color: AppColors.primary,
  fontSize: widget.fontSize,
  fontWeight: FontWeight.w600,
),
          ),
        ),

        Container(
          width: 3,
          height: 29,
          margin: const EdgeInsets.only(left: 5),
          color: AppColors.secondary,
        ),
      ],
    );
  }
}


class HudInfo extends StatelessWidget {
  final String title;
  final String value;

  const HudInfo({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF42C5FF),
            fontSize: 9,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          width: 65,
          height: 2,
          color: const Color(0xFF168BFF),
        ),
      ],
    );
  }
}

class HudGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF42C5FF).withOpacity(0.07)
      ..strokeWidth = 0.6;

    const spacing = 35.0;

    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

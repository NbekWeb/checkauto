import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../colors.dart';
import '../pages/dashboard/home_page.dart';
import '../pages/dashboard/map_page.dart';
import '../pages/dashboard/chats_page.dart';
import '../pages/dashboard/profile_page.dart';

class DashboardLayout extends StatefulWidget {
  const DashboardLayout({super.key});

  @override
  State<DashboardLayout> createState() => _DashboardLayoutState();
}

class _DashboardLayoutState extends State<DashboardLayout> {
  int _currentIndex = 0; // Start with home page (index 0)

  final List<Widget> _pages = [
    const HomePage(),
    const MapPage(),
    const ChatsPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        height: 98,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F5),
          boxShadow: [
            BoxShadow(
              color: const Color(0x3D6F6F6F), // #6F6F6F3D
              offset: const Offset(0, 0),
              blurRadius: 24,
              spreadRadius: 0,
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: 16, left: 20, right: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildNavItem(
                  iconPath: 'assets/icons/home.svg',
                  label: 'Главная',
                  index: 0,
                  isDark: isDark,
                ),
                _buildNavItem(
                  iconPath: 'assets/icons/map.svg',
                  label: 'Карта',
                  index: 1,
                  isDark: isDark,
                ),
                _buildSOSButton(isDark),
                _buildNavItem(
                  iconPath: 'assets/icons/chat.svg',
                  label: 'Чаты',
                  index: 2,
                  isDark: isDark,
                ),
                _buildNavItem(
                  iconPath: 'assets/icons/user.svg',
                  label: 'Профиль',
                  index: 3,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required String iconPath,
    required String label,
    required int index,
    required bool isDark,
  }) {
    final isActive = _currentIndex == index;
    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth =
        (screenWidth - 40) / 5; // 100% - 40px padding divided by 5 items

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Container(
        width: itemWidth,
        padding: const EdgeInsets.symmetric(vertical: 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              iconPath,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                isActive
                    ? (isDark ? Colors.white : Colors.black)
                    : (isDark
                          ? const Color(0xFF818B93)
                          : const Color(0xFF666666)),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive
                    ? (isDark ? Colors.white : Colors.black)
                    : (isDark
                          ? const Color(0xFF818B93)
                          : const Color(0xFF666666)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSOSButton(bool isDark) {
    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = (screenWidth - 40) / 5; // Same width as nav items

    return Container(
      width: itemWidth,
      child: Center(
        child: GestureDetector(
          onTap: () {
            // Handle SOS button tap
            _showSOSDialog();
          },
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment(-0.8, -0.6),
                end: Alignment(0.8, 0.6),
                colors: [Color(0xFFF67824), Color(0xFFF6A523)],
                stops: [0.0, 1.0],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF68324).withOpacity(0.3),
                  offset: const Offset(0, 4),
                  blurRadius: 12,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/sos.svg',
                width: 24,
                height: 12,
                colorFilter: const ColorFilter.mode(
                  Color(0xFFF4F4F4),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSOSDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('SOS'),
        content: const Text('Вызов экстренных служб'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Handle emergency call
            },
            child: const Text('Вызвать'),
          ),
        ],
      ),
    );
  }
}

import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:amana/features/found/presentation/screens/found_item_screen.dart';
import 'package:amana/features/home/presentation/screens/home_screen.dart';
import 'package:amana/features/lost/presentation/screens/lost_item_screen.dart';
import 'package:amana/features/profile/presentation/screens/profile_screen.dart';
import 'package:amana/features/reporting/presentation/screens/my_reports_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;
  int reportsInitialTab = 0;
  int reportsRefreshToken = 0;

  List<Widget> get screens => [
    HomeScreen(
      onLostTap: () => setState(() => selectedIndex = 1),
      onFoundTap: () => setState(() => selectedIndex = 2),
      onProfileTap: () => setState(() => selectedIndex = 4),
    ),
    LostItemScreen(onBack: () => setState(() => selectedIndex = 0)),
    FoundItemScreen(onBack: () => setState(() => selectedIndex = 0)),
    MyReportsScreen(
      key: ValueKey("$reportsInitialTab-$reportsRefreshToken"),
      initialTab: reportsInitialTab,
    ),
    ProfileScreen(
      onReportsTap: () => setState(() {
        reportsInitialTab = 0;
        reportsRefreshToken++;
        selectedIndex = 3;
      }),
      onClaimsTap: () => setState(() {
        reportsInitialTab = 1;
        reportsRefreshToken++;
        selectedIndex = 3;
      }),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: selectedIndex, children: screens),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 19, vertical: 15),
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(
                    color: AppColors.titleContainerClr,
                    width: 2,
                  ),
                ),
                child: GNav(
                  selectedIndex: selectedIndex,
                  onTabChange: (index) => setState(() {
                    selectedIndex = index;
                    if (index == 3) reportsRefreshToken++;
                  }),
                  gap: 5,
                  tabBackgroundColor: AppColors.primaryClr,
                  padding: EdgeInsets.all(6),
                  tabs: [
                    GButton(
                      icon: Icons.home,
                      leading: SvgPicture.asset(
                        'assets/icons/home.svg',
                        width: 34,
                        height: 34,
                      ),
                      text: 'Home',
                      textStyle: AppStyles.style16ExtraBold,
                    ),
                    GButton(
                      icon: Icons.search,
                      leading: SvgPicture.asset(
                        'assets/icons/lost.svg',
                        width: 34,
                        height: 34,
                      ),
                      text: 'Lost',
                      textStyle: AppStyles.style16ExtraBold,
                    ),
                    GButton(
                      icon: Icons.check_circle,
                      leading: SvgPicture.asset(
                        'assets/icons/found.svg',
                        width: 34,
                        height: 34,
                      ),
                      text: 'Found',
                      textStyle: AppStyles.style16ExtraBold,
                    ),
                    GButton(
                      icon: Icons.report,
                      leading: SvgPicture.asset(
                        'assets/icons/reports.svg',
                        width: 34,
                        height: 34,
                      ),
                      text: 'Reports',
                      textStyle: AppStyles.style16ExtraBold,
                    ),
                    GButton(
                      icon: Icons.person,
                      leading: SvgPicture.asset(
                        'assets/icons/profile.svg',
                        width: 34,
                        height: 34,
                      ),
                      text: 'Profile',
                      textStyle: AppStyles.style16ExtraBold,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

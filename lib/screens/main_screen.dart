import 'package:flutter/material.dart';
import '../widgets/yuuz_glass_nav.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../helpers/webview_manager.dart';
import '../screens/bookmarks_screen.dart';
import '../screens/home_screen.dart';
import '../screens/recent_list_screen.dart';
import '../utils/constants.dart';
import '../widgets/anime_drawer.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final WebViewManager webViewManagerController;
  late final PageController _pageController;
  final currentIndex = 0.obs;
  int? _targetPage;
  int _navigationEpoch = 0;

  final List<Widget> _pages = [
    const HomeScreen(),
    RecentListScreen(),
    BookMarksScreen(),
  ];
  final _titles = const ['Discover', 'Continue watching', 'My library'];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    webViewManagerController = Get.find<WebViewManager>();
    webViewManagerController.getVideoPlayerType();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AnimeDrawer(),
      extendBody: true,
      appBar: currentIndex.value == 0
          ? null
          : AppBar(
              toolbarHeight: 74,
              leadingWidth: 72,
              leading: Builder(
                builder: (context) => IconButton(
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  icon: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: tkDarkBlue,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: const Icon(Icons.grid_view_rounded, size: 20),
                  ),
                ),
              ),
              title: Text(
                _titles[currentIndex.value],
                style: GoogleFonts.dmSans(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.7,
                ),
              ),
            ),
      body: PageView(
        controller: _pageController,
        allowImplicitScrolling: true,
        onPageChanged: (index) { if (_targetPage == null && mounted) setState(() => currentIndex.value = index); },
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Future<void> _selectPage(int index) async {
    if (!_pageController.hasClients || index == currentIndex.value && _targetPage == null) return;
    final epoch = ++_navigationEpoch;
    _targetPage = index;
    setState(() => currentIndex.value = index);
    try {
      if (MediaQuery.disableAnimationsOf(context)) {
        _pageController.jumpToPage(index);
      } else {
        await _pageController.animateToPage(index, duration: const Duration(milliseconds: 360), curve: Curves.easeOutCubic);
      }
    } finally {
      if (mounted && epoch == _navigationEpoch) {
        _targetPage = null;
        final actual = _pageController.hasClients ? _pageController.page?.round() : null;
        if (actual != null && actual != currentIndex.value) setState(() => currentIndex.value = actual);
      }
    }
  }

  Widget _buildBottomNavigation() => SafeArea(
    minimum: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    child: Center(heightFactor: 1, child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: YuuzGlassNav(index: currentIndex.value, onSelected: _selectPage),
    )),
  );
}

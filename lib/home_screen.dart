import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'responsive.dart';
import 'animated_widgets.dart';
import 'app_state.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;

  final List<NavigationTab> _tabs = [
    NavigationTab(
      label: 'الرئيسية',
      icon: Icons.home_rounded,
      url: 'https://your-website.com',
    ),
    NavigationTab(
      label: 'المكتبة',
      icon: Icons.library_books_rounded,
      url: 'https://library.your-website.com',
    ),
    NavigationTab(
      label: 'الدروس',
      icon: Icons.school_rounded,
      url: 'https://courses.your-website.com',
    ),
    NavigationTab(
      label: 'الامتحانات',
      icon: Icons.quiz_rounded,
      url: 'https://exams.your-website.com',
    ),
    NavigationTab(
      label: 'الملف الشخصي',
      icon: Icons.person_rounded,
      url: 'https://profile.your-website.com',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _tabs.length,
      vsync: this,
      initialIndex: _currentIndex,
    );
    _tabController.addListener(_handleTabChange);
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _currentIndex = _tabController.index;
      });
      ref.read(navigationProvider.notifier).setCurrentIndex(_currentIndex);
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final connectivity = ref.watch(connectivityProvider);
    final appSettings = ref.watch(appSettingsProvider);

    return Scaffold(
      body: Column(
        children: [
          // Connectivity Banner
          connectivity.when(
            data: (state) => ConnectivityBanner(
              isConnected: state == ConnectivityState.connected,
              onRetry: () => ref.refresh(connectivityProvider),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // App Bar
          _buildModernAppBar(context),

          // Main Content
          Expanded(
            child: ResponsiveBuilder(
              mobile: _buildMobileView(),
              tablet: _buildTabletView(),
              desktop: _buildDesktopView(),
            ),
          ),
        ],
      ),

      // Modern Bottom Navigation
      bottomNavigationBar: _buildBottomNavigationBar(context),

      // Floating Action Button
      floatingActionButton: FloatingActionButton3D(
        onPressed: () => context.push('/search'),
        tooltip: 'بحث',
        child: const Icon(Icons.search_rounded),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildModernAppBar(BuildContext context) {
    return Container(
      padding: context.responsiveSafeArea,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Title
          Expanded(
            child: Text(
              'الأكاديمية الاحترافية',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Theme Toggle
          IconButton(
            onPressed: () => ref.read(appSettingsProvider.notifier).toggleTheme(),
            icon: Icon(
              ref.watch(appSettingsProvider).isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            tooltip: 'تبديل المظهر',
          ),

          // Settings
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_rounded),
            tooltip: 'الإعدادات',
          ),
        ],
      ),
    ).animate()
      .fadeIn(duration: 800.ms)
      .slideY(begin: -0.2, end: 0, duration: 800.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildMobileView() {
    return TabBarView(
      controller: _tabController,
      children: _tabs.asMap().entries.map((entry) {
        return WebViewTab(
          index: entry.key,
          tab: entry.value,
        );
      }).toList(),
    );
  }

  Widget _buildTabletView() {
    return Row(
      children: [
        // Sidebar Navigation
        Container(
          width: 200,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
            border: Border(
              right: BorderSide(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
              ),
            ),
          ),
          child: Column(
            children: _tabs.asMap().entries.map((entry) {
              final isSelected = entry.key == _currentIndex;
              return ModernCard(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                color: isSelected 
                    ? Theme.of(context).colorScheme.primaryContainer 
                    : null,
                onTap: () {
                  _tabController.animateTo(entry.key);
                },
                child: Row(
                  children: [
                    Icon(
                      entry.value.icon,
                      color: isSelected 
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        entry.value.label,
                        style: TextStyle(
                          color: isSelected 
                              ? Theme.of(context).colorScheme.onPrimaryContainer
                              : Theme.of(context).colorScheme.onSurface,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),

        // Main Content
        Expanded(
          child: WebViewTab(
            index: _currentIndex,
            tab: _tabs[_currentIndex],
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopView() {
    return _buildTabletView(); // Same as tablet for now, could be enhanced further
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    if (!context.isMobile) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          _tabController.animateTo(index);
        },
        destinations: _tabs.asMap().entries.map((entry) {
          return NavigationDestination(
            icon: Icon(entry.value.icon),
            selectedIcon: Icon(
              entry.value.icon,
              color: Theme.of(context).colorScheme.primary,
            ),
            label: entry.value.label,
          );
        }).toList(),
      ),
    ).animate()
      .fadeIn(duration: 1000.ms, delay: 300.ms)
      .slideY(begin: 1, end: 0, duration: 800.ms, curve: Curves.easeOutQuart);
  }
}

class NavigationTab {
  final String label;
  final IconData icon;
  final String url;

  const NavigationTab({
    required this.label,
    required this.icon,
    required this.url,
  });
}

class WebViewTab extends ConsumerWidget {
  final int index;
  final NavigationTab tab;

  const WebViewTab({
    Key? key,
    required this.index,
    required this.tab,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: ModernCard(
        child: InkWell(
          onTap: () => context.push('/webview/$index'),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 200,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  tab.icon,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  tab.label,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'انقر للفتح',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

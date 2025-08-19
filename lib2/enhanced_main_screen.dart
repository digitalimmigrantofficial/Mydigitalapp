import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:ui' as ui;
import 'dart:html' as html;
import 'dart:async';
import 'dart:js' as js;
import 'package:flutter/services.dart';
import 'splash_screen.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
//import 'services/notification_service.dart';
//import 'services/search_service.dart';
//import 'widgets/animated_widgets.dart';
//import 'widgets/modern_buttons.dart';
//import 'widgets/modern_card.dart';
//import 'widgets/modern_navigation.dart';
//import 'widgets/visual_effects.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'widgets/modern_card.dart';
import 'widgets/modern_buttons.dart';
import 'widgets/modern_navigation.dart';
import 'widgets/animated_widgets.dart';
import 'widgets/visual_effects.dart';
import 'services/notification_service.dart';
import 'services/search_service.dart';

class EnhancedMainScreen extends StatefulWidget {
  const EnhancedMainScreen({super.key});

  @override
  State<EnhancedMainScreen> createState() => _EnhancedMainScreenState();
}

class _EnhancedMainScreenState extends State<EnhancedMainScreen>
    with TickerProviderStateMixin {
  late AnimationController _backgroundController;
  late AnimationController _contentController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );
    
    _contentController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _backgroundController.repeat();
    _contentController.forward();
    
    // إضافة إشعارات تجريبية
    _addSampleNotifications();
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _addSampleNotifications() {
    Future.delayed(const Duration(seconds: 2), () {
      NotificationService().showWelcomeNotification();
    });
    
    Future.delayed(const Duration(seconds: 5), () {
      NotificationService().showUpdateNotification();
    });
    
    Future.delayed(const Duration(seconds: 8), () {
      NotificationService().showCourseReminder('البرمجة المتقدمة');
    });
    
    Future.delayed(const Duration(seconds: 12), () {
      NotificationService().showAchievementNotification('إكمال 10 دروس');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // خلفية متحركة
          AnimatedGradientBackground(
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.secondary,
              Theme.of(context).colorScheme.tertiary,
            ],
            duration: const Duration(seconds: 8),
            child: const FloatingParticles(
              numberOfParticles: 30,
              particleColor: Colors.white,
            ),
          ),
          
          // المحتوى الرئيسي
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: _buildContent(),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigation(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // شعار متحرك
          PulsingWidget(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.school_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // عنوان متحرك
          Expanded(
            child: TypewriterText(
              text: 'أكاديميك برو المحسن',
              textStyle: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              duration: const Duration(milliseconds: 100),
            ),
          ),
          
          // زر البحث
          ModernButton(
            text: '',
            icon: Icons.search_rounded,
            style: ModernButtonStyle.glass,
            onPressed: _showSearchDialog,
          ),
          
          const SizedBox(width: 12),
          
          // زر الإشعارات
          StreamBuilder<List<AppNotification>>(
            stream: NotificationService().notificationStream,
            builder: (context, snapshot) {
              final unreadCount = NotificationService().unreadCount;
              return Stack(
                children: [
                  ModernButton(
                    text: '',
                    icon: Icons.notifications_rounded,
                    style: ModernButtonStyle.glass,
                    onPressed: _showNotifications,
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: AnimatedCounter(
                        value: unreadCount,
                        textStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        prefix: '',
                        suffix: '',
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return AnimatedBuilder(
      animation: _contentController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (1 - _contentController.value) * 50),
          child: Opacity(
            opacity: _contentController.value,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWelcomeSection(),
                  const SizedBox(height: 24),
                  _buildStatsSection(),
                  const SizedBox(height: 24),
                  _buildFeaturesSection(),
                  const SizedBox(height: 24),
                  _buildQuickActionsSection(),
                  const SizedBox(height: 100), // مساحة للـ FAB
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomeSection() {
    return GlassmorphismContainer(
      blur: 15,
      opacity: 0.2,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.waving_hand_rounded,
                  color: Colors.white,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'مرحباً بك في التطبيق المحسن!',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'استكشف الميزات الجديدة والتحسينات المتطورة التي تم إضافتها لتحسين تجربتك التعليمية.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white.withOpacity(0.9),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.school_rounded,
            title: 'الدورات',
            value: 25,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            icon: Icons.book_rounded,
            title: 'الكتب',
            value: 150,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            icon: Icons.emoji_events_rounded,
            title: 'الإنجازات',
            value: 12,
            color: Colors.amber,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required int value,
    required Color color,
  }) {
    return ModernCard(
      enableGlow: true,
      enableHover: true,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: color,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            AnimatedCounter(
              value: value,
              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              duration: const Duration(milliseconds: 1500),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الميزات الجديدة',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        _buildFeatureCard(
          icon: Icons.animation_rounded,
          title: 'رسوم متحركة متطورة',
          description: 'تأثيرات بصرية جذابة وانتقالات سلسة',
          color: Colors.purple,
        ),
        const SizedBox(height: 12),
        _buildFeatureCard(
          icon: Icons.notifications_active_rounded,
          title: 'إشعارات ذكية',
          description: 'نظام إشعارات متقدم مع تصنيف وإدارة ذكية',
          color: Colors.orange,
        ),
        const SizedBox(height: 12),
        _buildFeatureCard(
          icon: Icons.search_rounded,
          title: 'بحث متقدم',
          description: 'محرك بحث ذكي مع اقتراحات وفلترة متطورة',
          color: Colors.teal,
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return ModernCard(
      enableHover: true,
      enableParallax: true,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(description),
        ),
      ),
    );
  }

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إجراءات سريعة',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ModernButton(
                text: 'تجربة الرسوم المتحركة',
                icon: Icons.play_circle_rounded,
                style: ModernButtonStyle.gradient,
                gradientColors: [Colors.purple, Colors.pink],
                onPressed: _showAnimationDemo,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ModernButton(
                text: 'اختبار الإشعارات',
                icon: Icons.notification_add_rounded,
                style: ModernButtonStyle.gradient,
                gradientColors: [Colors.blue, Colors.cyan],
                onPressed: _testNotifications,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ModernButton(
            text: 'استكشاف البحث المتقدم',
            icon: Icons.explore_rounded,
            style: ModernButtonStyle.gradient,
            gradientColors: [Colors.green, Colors.teal],
            onPressed: _showSearchDialog,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavigation() {
    return ModernBottomNavBar(
      currentIndex: _selectedIndex,
      onTap: (index) {
        setState(() => _selectedIndex = index);
        HapticFeedback.selectionClick();
      },
      enableFloating: true,
      enableGlow: true,
      items: const [
        ModernNavItem(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          label: 'الرئيسية',
        ),
        ModernNavItem(
          icon: Icons.school_outlined,
          selectedIcon: Icons.school_rounded,
          label: 'الدورات',
        ),
        ModernNavItem(
          icon: Icons.book_outlined,
          selectedIcon: Icons.book_rounded,
          label: 'المكتبة',
        ),
        ModernNavItem(
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: 'الملف الشخصي',
        ),
      ],
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionBubble(
      mainButton: FloatingActionButtonModern(
        icon: Icons.add_rounded,
        onPressed: () {},
        enablePulse: true,
        enableRotation: true,
      ),
      items: [
        FloatingBubbleItem(
          icon: Icons.video_call_rounded,
          label: 'مكالمة فيديو',
          onPressed: () => _showFeatureDialog('مكالمة فيديو'),
          color: Colors.green,
        ),
        FloatingBubbleItem(
          icon: Icons.chat_rounded,
          label: 'محادثة',
          onPressed: () => _showFeatureDialog('محادثة'),
          color: Colors.blue,
        ),
        FloatingBubbleItem(
          icon: Icons.note_add_rounded,
          label: 'ملاحظة جديدة',
          onPressed: () => _showFeatureDialog('ملاحظة جديدة'),
          color: Colors.orange,
        ),
        FloatingBubbleItem(
          icon: Icons.camera_alt_rounded,
          label: 'كاميرا',
          onPressed: () => _showFeatureDialog('كاميرا'),
          color: Colors.purple,
        ),
      ],
    );
  }

  void _showSearchDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AdvancedSearchDialog(
        onSearch: (query) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم البحث عن: $query'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const NotificationPanel(),
    );
  }

  void _showAnimationDemo() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'عرض الرسوم المتحركة',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              
              // عرض مختلف الرسوم المتحركة
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  PulsingWidget(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Icon(Icons.favorite, color: Colors.white),
                    ),
                  ),
                  BouncingWidget(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Icon(Icons.star, color: Colors.white),
                    ),
                  ),
                  RotatingWidget(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Icon(Icons.refresh, color: Colors.white),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              ModernButton(
                text: 'إغلاق',
                onPressed: () => Navigator.pop(context),
                style: ModernButtonStyle.filled,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _testNotifications() {
    final notifications = [
      () => NotificationService().addNotification(AppNotification(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}',
        title: 'إشعار تجريبي',
        message: 'هذا إشعار تجريبي لاختبار النظام',
        type: NotificationType.info,
        timestamp: DateTime.now(),
        icon: Icons.science_rounded,
        color: Colors.blue,
      )),
      () => NotificationService().addNotification(AppNotification(
        id: 'success_${DateTime.now().millisecondsSinceEpoch}',
        title: 'تم بنجاح!',
        message: 'تم إكمال العملية بنجاح',
        type: NotificationType.success,
        timestamp: DateTime.now(),
        icon: Icons.check_circle_rounded,
        color: Colors.green,
      )),
      () => NotificationService().addNotification(AppNotification(
        id: 'warning_${DateTime.now().millisecondsSinceEpoch}',
        title: 'تحذير',
        message: 'يرجى الانتباه لهذا التحذير المهم',
        type: NotificationType.warning,
        timestamp: DateTime.now(),
        icon: Icons.warning_rounded,
        color: Colors.orange,
      )),
    ];

    for (int i = 0; i < notifications.length; i++) {
      Future.delayed(Duration(milliseconds: i * 1000), notifications[i]);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم إرسال إشعارات تجريبية'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showFeatureDialog(String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(feature),
        content: Text('ميزة $feature ستكون متاحة قريباً'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }
}


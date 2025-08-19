import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math' as math;

// مكون البحث المتقدم
class AdvancedSearchWidget extends StatefulWidget {
  final Function(String query, Map<String, dynamic> filters) onSearch;
  final List<String> suggestions;
  final List<SearchFilter> filters;

  const AdvancedSearchWidget({
    super.key,
    required this.onSearch,
    this.suggestions = const [],
    this.filters = const [],
  });

  @override
  State<AdvancedSearchWidget> createState() => _AdvancedSearchWidgetState();
}

class _AdvancedSearchWidgetState extends State<AdvancedSearchWidget>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  bool _showSuggestions = false;
  bool _showFilters = false;
  List<String> _filteredSuggestions = [];
  Map<String, dynamic> _selectedFilters = {};
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _searchController.addListener(_onSearchChanged);
    _searchFocusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _animationController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text;
    
    // إلغاء المؤقت السابق
    _debounceTimer?.cancel();
    
    // تحديث الاقتراحات
    setState(() {
      _filteredSuggestions = widget.suggestions
          .where((suggestion) => suggestion.toLowerCase().contains(query.toLowerCase()))
          .take(5)
          .toList();
      _showSuggestions = query.isNotEmpty && _filteredSuggestions.isNotEmpty;
    });

    // البحث الفوري مع تأخير
    if (query.isNotEmpty) {
      _debounceTimer = Timer(const Duration(milliseconds: 500), () {
        widget.onSearch(query, _selectedFilters);
      });
    }
  }

  void _onFocusChanged() {
    if (_searchFocusNode.hasFocus) {
      _animationController.forward();
    } else {
      _animationController.reverse();
      setState(() {
        _showSuggestions = false;
      });
    }
  }

  void _toggleFilters() {
    setState(() {
      _showFilters = !_showFilters;
    });
    HapticFeedback.lightImpact();
  }

  void _selectSuggestion(String suggestion) {
    _searchController.text = suggestion;
    _searchFocusNode.unfocus();
    widget.onSearch(suggestion, _selectedFilters);
  }

  void _updateFilter(String key, dynamic value) {
    setState(() {
      _selectedFilters[key] = value;
    });
    widget.onSearch(_searchController.text, _selectedFilters);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSearchBar(),
        if (_showSuggestions) _buildSuggestions(),
        if (_showFilters) _buildFilters(),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                hintText: 'ابحث عن الدورات أو المحتوى...',
                prefixIcon: AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1.0 + (_fadeAnimation.value * 0.1),
                      child: Icon(
                        Icons.search_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    );
                  },
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
              onSubmitted: (query) {
                widget.onSearch(query, _selectedFilters);
              },
            ),
          ),
          if (widget.filters.isNotEmpty)
            IconButton(
              icon: Icon(
                _showFilters ? Icons.filter_list_off : Icons.filter_list,
                color: Theme.of(context).colorScheme.primary,
              ),
              onPressed: _toggleFilters,
            ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: Icon(
                Icons.clear,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              onPressed: () {
                _searchController.clear();
                widget.onSearch('', _selectedFilters);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -10 * (1 - _fadeAnimation.value)),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Container(
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                children: _filteredSuggestions.map((suggestion) {
                  return ListTile(
                    leading: Icon(
                      Icons.search,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                    title: Text(suggestion),
                    onTap: () => _selectSuggestion(suggestion),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilters() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'فلاتر البحث',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...widget.filters.map((filter) => _buildFilterWidget(filter)),
        ],
      ),
    );
  }

  Widget _buildFilterWidget(SearchFilter filter) {
    switch (filter.type) {
      case FilterType.dropdown:
        return _buildDropdownFilter(filter);
      case FilterType.range:
        return _buildRangeFilter(filter);
      case FilterType.checkbox:
        return _buildCheckboxFilter(filter);
      case FilterType.chips:
        return _buildChipsFilter(filter);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildDropdownFilter(SearchFilter filter) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: _selectedFilters[filter.key],
        decoration: InputDecoration(
          labelText: filter.label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        items: filter.options.map((option) {
          return DropdownMenuItem<String>(
            value: option,
            child: Text(option),
          );
        }).toList(),
        onChanged: (value) => _updateFilter(filter.key, value),
      ),
    );
  }

  Widget _buildRangeFilter(SearchFilter filter) {
    final currentValue = _selectedFilters[filter.key] as RangeValues? ?? 
        RangeValues(filter.min ?? 0, filter.max ?? 100);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(filter.label),
          RangeSlider(
            values: currentValue,
            min: filter.min ?? 0,
            max: filter.max ?? 100,
            divisions: 10,
            labels: RangeLabels(
              currentValue.start.round().toString(),
              currentValue.end.round().toString(),
            ),
            onChanged: (values) => _updateFilter(filter.key, values),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckboxFilter(SearchFilter filter) {
    final isChecked = _selectedFilters[filter.key] as bool? ?? false;
    
    return CheckboxListTile(
      title: Text(filter.label),
      value: isChecked,
      onChanged: (value) => _updateFilter(filter.key, value ?? false),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildChipsFilter(SearchFilter filter) {
    final selectedOptions = _selectedFilters[filter.key] as List<String>? ?? [];
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(filter.label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: filter.options.map((option) {
              final isSelected = selectedOptions.contains(option);
              return FilterChip(
                label: Text(option),
                selected: isSelected,
                onSelected: (selected) {
                  final newSelection = List<String>.from(selectedOptions);
                  if (selected) {
                    newSelection.add(option);
                  } else {
                    newSelection.remove(option);
                  }
                  _updateFilter(filter.key, newSelection);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// نموذج فلتر البحث
class SearchFilter {
  final String key;
  final String label;
  final FilterType type;
  final List<String> options;
  final double? min;
  final double? max;

  const SearchFilter({
    required this.key,
    required this.label,
    required this.type,
    this.options = const [],
    this.min,
    this.max,
  });
}

enum FilterType { dropdown, range, checkbox, chips }

// مكون الإشعارات المتقدمة
class AdvancedNotificationWidget extends StatefulWidget {
  final List<NotificationItem> notifications;
  final Function(NotificationItem) onNotificationTap;
  final Function(NotificationItem) onNotificationDismiss;
  final Function() onMarkAllAsRead;

  const AdvancedNotificationWidget({
    super.key,
    required this.notifications,
    required this.onNotificationTap,
    required this.onNotificationDismiss,
    required this.onMarkAllAsRead,
  });

  @override
  State<AdvancedNotificationWidget> createState() => _AdvancedNotificationWidgetState();
}

class _AdvancedNotificationWidgetState extends State<AdvancedNotificationWidget>
    with TickerProviderStateMixin {
  late AnimationController _listAnimationController;
  final List<AnimationController> _itemControllers = [];

  @override
  void initState() {
    super.initState();
    _listAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // إنشاء متحكمات الحركة لكل عنصر
    for (int i = 0; i < widget.notifications.length; i++) {
      final controller = AnimationController(
        duration: Duration(milliseconds: 300 + (i * 50)),
        vsync: this,
      );
      _itemControllers.add(controller);
    }

    _startAnimations();
  }

  void _startAnimations() async {
    _listAnimationController.forward();
    
    for (int i = 0; i < _itemControllers.length; i++) {
      await Future.delayed(const Duration(milliseconds: 50));
      if (mounted) {
        _itemControllers[i].forward();
      }
    }
  }

  @override
  void dispose() {
    _listAnimationController.dispose();
    for (final controller in _itemControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: _buildNotificationsList(),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'الإشعارات',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          TextButton.icon(
            onPressed: widget.onMarkAllAsRead,
            icon: const Icon(Icons.done_all),
            label: const Text('تحديد الكل كمقروء'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList() {
    if (widget.notifications.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.notifications.length,
      itemBuilder: (context, index) {
        if (index < _itemControllers.length) {
          return _buildNotificationItem(
            widget.notifications[index],
            _itemControllers[index],
            index,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildNotificationItem(
    NotificationItem notification,
    AnimationController controller,
    int index,
  ) {
    final slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.easeOutCubic,
    ));

    final fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.easeIn,
    ));

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return SlideTransition(
          position: slideAnimation,
          child: FadeTransition(
            opacity: fadeAnimation,
            child: Dismissible(
              key: Key(notification.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.delete,
                  color: Colors.white,
                ),
              ),
              onDismissed: (_) => widget.onNotificationDismiss(notification),
              child: _buildNotificationCard(notification),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNotificationCard(NotificationItem notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: notification.isRead 
            ? Theme.of(context).colorScheme.surface
            : Theme.of(context).colorScheme.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: notification.isRead
              ? Theme.of(context).colorScheme.outline.withOpacity(0.2)
              : Theme.of(context).colorScheme.primary.withOpacity(0.3),
        ),
      ),
      child: ListTile(
        leading: _buildNotificationIcon(notification),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.body),
            const SizedBox(height: 4),
            Text(
              _formatTime(notification.timestamp),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        trailing: !notification.isRead
            ? Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              )
            : null,
        onTap: () => widget.onNotificationTap(notification),
        contentPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildNotificationIcon(NotificationItem notification) {
    IconData iconData;
    Color iconColor;

    switch (notification.type) {
      case NotificationType.course:
        iconData = Icons.school;
        iconColor = Colors.blue;
        break;
      case NotificationType.message:
        iconData = Icons.message;
        iconColor = Colors.green;
        break;
      case NotificationType.system:
        iconData = Icons.settings;
        iconColor = Colors.orange;
        break;
      case NotificationType.achievement:
        iconData = Icons.star;
        iconColor = Colors.amber;
        break;
      default:
        iconData = Icons.notifications;
        iconColor = Theme.of(context).colorScheme.primary;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        iconData,
        color: iconColor,
        size: 24,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد إشعارات',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ستظهر الإشعارات الجديدة هنا',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inHours < 1) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inDays < 1) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} يوم';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}

// نموذج عنصر الإشعار
class NotificationItem {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final Map<String, dynamic>? data;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.data,
  });
}

enum NotificationType { course, message, system, achievement, general }

// مكون التحكم في الصوت والاهتزاز
class HapticFeedbackHelper {
  static void lightImpact() {
    HapticFeedback.lightImpact();
  }

  static void mediumImpact() {
    HapticFeedback.mediumImpact();
  }

  static void heavyImpact() {
    HapticFeedback.heavyImpact();
  }

  static void selectionClick() {
    HapticFeedback.selectionClick();
  }
}

// مكون التحميل المتقدم
class AdvancedLoadingWidget extends StatefulWidget {
  final String message;
  final LoadingType type;
  final Color? color;
  final double size;

  const AdvancedLoadingWidget({
    super.key,
    this.message = 'جاري التحميل...',
    this.type = LoadingType.circular,
    this.color,
    this.size = 50.0,
  });

  @override
  State<AdvancedLoadingWidget> createState() => _AdvancedLoadingWidgetState();
}

class _AdvancedLoadingWidgetState extends State<AdvancedLoadingWidget>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLoadingIndicator(),
        const SizedBox(height: 16),
        Text(
          widget.message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: widget.color ?? Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingIndicator() {
    switch (widget.type) {
      case LoadingType.circular:
        return _buildCircularLoader();
      case LoadingType.dots:
        return _buildDotsLoader();
      case LoadingType.pulse:
        return _buildPulseLoader();
      case LoadingType.wave:
        return _buildWaveLoader();
      default:
        return _buildCircularLoader();
    }
  }

  Widget _buildCircularLoader() {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _animation.value * 2 * math.pi,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  widget.color ?? Theme.of(context).colorScheme.primary,
                  (widget.color ?? Theme.of(context).colorScheme.primary).withOpacity(0.3),
                ],
              ),
            ),
            child: const Icon(
              Icons.school_rounded,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }

  Widget _buildDotsLoader() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            final delay = index * 0.2;
            final animationValue = (_animation.value + delay) % 1.0;
            final scale = 0.5 + (0.5 * math.sin(animationValue * 2 * math.pi));
            
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: widget.color ?? Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildPulseLoader() {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final scale = 0.8 + (0.4 * math.sin(_animation.value * 2 * math.pi));
        final opacity = 0.5 + (0.5 * math.sin(_animation.value * 2 * math.pi));
        
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: widget.color ?? Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.school_rounded,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWaveLoader() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            final delay = index * 0.1;
            final animationValue = (_animation.value + delay) % 1.0;
            final height = 20 + (20 * math.sin(animationValue * 2 * math.pi));
            
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 4,
              height: height,
              decoration: BoxDecoration(
                color: widget.color ?? Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          },
        );
      }),
    );
  }
}

enum LoadingType { circular, dots, pulse, wave }

// مكون الإعدادات المتقدمة
class AdvancedSettingsWidget extends StatefulWidget {
  final List<SettingItem> settings;
  final Function(String key, dynamic value) onSettingChanged;

  const AdvancedSettingsWidget({
    super.key,
    required this.settings,
    required this.onSettingChanged,
  });

  @override
  State<AdvancedSettingsWidget> createState() => _AdvancedSettingsWidgetState();
}

class _AdvancedSettingsWidgetState extends State<AdvancedSettingsWidget> {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.settings.length,
      itemBuilder: (context, index) {
        final setting = widget.settings[index];
        return _buildSettingItem(setting);
      },
    );
  }

  Widget _buildSettingItem(SettingItem setting) {
    switch (setting.type) {
      case SettingType.toggle:
        return _buildToggleSetting(setting);
      case SettingType.slider:
        return _buildSliderSetting(setting);
      case SettingType.dropdown:
        return _buildDropdownSetting(setting);
      case SettingType.action:
        return _buildActionSetting(setting);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildToggleSetting(SettingItem setting) {
    return SwitchListTile(
      title: Text(setting.title),
      subtitle: setting.subtitle != null ? Text(setting.subtitle!) : null,
      value: setting.value as bool? ?? false,
      onChanged: (value) {
        widget.onSettingChanged(setting.key, value);
      },
      secondary: setting.icon != null ? Icon(setting.icon) : null,
    );
  }

  Widget _buildSliderSetting(SettingItem setting) {
    final currentValue = setting.value as double? ?? 0.0;
    
    return ListTile(
      title: Text(setting.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (setting.subtitle != null) Text(setting.subtitle!),
          Slider(
            value: currentValue,
            min: setting.min ?? 0.0,
            max: setting.max ?? 100.0,
            divisions: setting.divisions,
            label: currentValue.round().toString(),
            onChanged: (value) {
              widget.onSettingChanged(setting.key, value);
            },
          ),
        ],
      ),
      leading: setting.icon != null ? Icon(setting.icon) : null,
    );
  }

  Widget _buildDropdownSetting(SettingItem setting) {
    return ListTile(
      title: Text(setting.title),
      subtitle: setting.subtitle != null ? Text(setting.subtitle!) : null,
      trailing: DropdownButton<String>(
        value: setting.value as String?,
        items: setting.options?.map((option) {
          return DropdownMenuItem<String>(
            value: option,
            child: Text(option),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            widget.onSettingChanged(setting.key, value);
          }
        },
      ),
      leading: setting.icon != null ? Icon(setting.icon) : null,
    );
  }

  Widget _buildActionSetting(SettingItem setting) {
    return ListTile(
      title: Text(setting.title),
      subtitle: setting.subtitle != null ? Text(setting.subtitle!) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        widget.onSettingChanged(setting.key, null);
      },
      leading: setting.icon != null ? Icon(setting.icon) : null,
    );
  }
}

// نموذج عنصر الإعداد
class SettingItem {
  final String key;
  final String title;
  final String? subtitle;
  final SettingType type;
  final dynamic value;
  final IconData? icon;
  final List<String>? options;
  final double? min;
  final double? max;
  final int? divisions;

  const SettingItem({
    required this.key,
    required this.title,
    this.subtitle,
    required this.type,
    this.value,
    this.icon,
    this.options,
    this.min,
    this.max,
    this.divisions,
  });
}

enum SettingType { toggle, slider, dropdown, action }


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'dart:ui';
class ModernBottomNavBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;
  final List<ModernNavItem> items;
  final Color? backgroundColor;
  final Color? selectedColor;
  final Color? unselectedColor;
  final double height;
  final bool enableFloating;
  final bool enableGlow;

  const ModernBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor,
    this.selectedColor,
    this.unselectedColor,
    this.height = 80,
    this.enableFloating = true,
    this.enableGlow = false,
  });

  @override
  State<ModernBottomNavBar> createState() => _ModernBottomNavBarState();
}

class ModernNavItem {
  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final Color? color;

  const ModernNavItem({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.color,
  });
}

class _ModernBottomNavBarState extends State<ModernBottomNavBar>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _glowController;
  late List<AnimationController> _itemControllers;
  
  late Animation<Offset> _slideAnimation;
  late Animation<double> _glowAnimation;
  late List<Animation<double>> _itemAnimations;

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _itemControllers = List.generate(
      widget.items.length,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 200),
        vsync: this,
      ),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));
    
    _itemAnimations = _itemControllers.map((controller) =>
      Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.elasticOut,
      ))
    ).toList();
    
    // تأخير ظهور العناصر
    Future.delayed(const Duration(milliseconds: 100), () {
      _slideController.forward();
      for (int i = 0; i < _itemControllers.length; i++) {
        Future.delayed(Duration(milliseconds: i * 100), () {
          _itemControllers[i].forward();
        });
      }
    });
    
    if (widget.enableGlow) {
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    _glowController.dispose();
    for (final controller in _itemControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _slideController,
        _glowController,
        ..._itemControllers,
      ]),
      builder: (context, child) {
        return SlideTransition(
          position: _slideAnimation,
          child: Container(
            margin: widget.enableFloating 
                ? const EdgeInsets.all(16)
                : EdgeInsets.zero,
            decoration: BoxDecoration(
              color: widget.backgroundColor ?? Theme.of(context).colorScheme.surface,
              borderRadius: widget.enableFloating 
                  ? BorderRadius.circular(25)
                  : const BorderRadius.vertical(top: Radius.circular(25)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 0,
                  offset: const Offset(0, -5),
                ),
                if (widget.enableGlow)
                  BoxShadow(
                    color: (widget.selectedColor ?? Theme.of(context).colorScheme.primary)
                        .withOpacity(_glowAnimation.value * 0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: widget.enableFloating 
                  ? BorderRadius.circular(25)
                  : const BorderRadius.vertical(top: Radius.circular(25)),
              child: Container(
                height: widget.height,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    widget.items.length,
                    (index) => _buildNavItem(index),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(int index) {
    final item = widget.items[index];
    final isSelected = index == widget.currentIndex;
    final selectedColor = widget.selectedColor ?? Theme.of(context).colorScheme.primary;
    final unselectedColor = widget.unselectedColor ?? Theme.of(context).colorScheme.onSurfaceVariant;

    return Expanded(
      child: ScaleTransition(
        scale: _itemAnimations[index],
        child: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onTap(index);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? selectedColor.withOpacity(0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    isSelected 
                        ? (item.selectedIcon ?? item.icon)
                        : item.icon,
                    color: isSelected ? selectedColor : unselectedColor,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? selectedColor : unselectedColor,
                  ),
                  child: Text(item.label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ModernAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double elevation;
  final bool enableGradient;
  final List<Color>? gradientColors;
  final bool enableGlass;

  const ModernAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = true,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 0,
    this.enableGradient = false,
    this.gradientColors,
    this.enableGlass = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<ModernAppBar> createState() => _ModernAppBarState();
}

class _ModernAppBarState extends State<ModernAppBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
    ));
    
    _controller.forward();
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
        return FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Container(
              decoration: BoxDecoration(
                gradient: widget.enableGradient
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: widget.gradientColors ?? [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.secondary,
                        ],
                      )
                    : null,
                color: !widget.enableGradient 
                    ? (widget.backgroundColor ?? Theme.of(context).colorScheme.surface)
                    : null,
                boxShadow: widget.elevation > 0 ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: widget.elevation * 2,
                    offset: Offset(0, widget.elevation),
                  ),
                ] : null,
              ),
              child: widget.enableGlass
                  ? _buildGlassAppBar()
                  : _buildRegularAppBar(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGlassAppBar() {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.8),
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                width: 1,
              ),
            ),
          ),
          child: _buildAppBarContent(),
        ),
      ),
    );
  }

  Widget _buildRegularAppBar() {
    return _buildAppBarContent();
  }

  Widget _buildAppBarContent() {
    return SafeArea(
      child: Container(
        height: kToolbarHeight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            if (widget.leading != null)
              widget.leading!
            else if (Navigator.of(context).canPop())
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded),
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                ),
              ),
            
            if (widget.centerTitle) const Spacer(),
            
            Expanded(
              flex: widget.centerTitle ? 0 : 1,
              child: Text(
                widget.title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: widget.foregroundColor ?? 
                      (widget.enableGradient 
                          ? Colors.white 
                          : Theme.of(context).colorScheme.onSurface),
                ),
                textAlign: widget.centerTitle ? TextAlign.center : TextAlign.start,
              ),
            ),
            
            if (widget.centerTitle) const Spacer(),
            
            if (widget.actions != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: widget.actions!,
              ),
          ],
        ),
      ),
    );
  }
}

class ModernDrawer extends StatefulWidget {
  final Widget header;
  final List<ModernDrawerItem> items;
  final Color? backgroundColor;
  final double width;

  const ModernDrawer({
    super.key,
    required this.header,
    required this.items,
    this.backgroundColor,
    this.width = 300,
  });

  @override
  State<ModernDrawer> createState() => _ModernDrawerState();
}

class ModernDrawerItem {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool isSelected;
  final Color? color;

  const ModernDrawerItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.isSelected = false,
    this.color,
  });
}

class _ModernDrawerState extends State<ModernDrawer>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late List<AnimationController> _itemControllers;
  
  late Animation<Offset> _slideAnimation;
  late List<Animation<double>> _itemAnimations;

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _itemControllers = List.generate(
      widget.items.length,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 200),
        vsync: this,
      ),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _itemAnimations = _itemControllers.map((controller) =>
      Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeOutBack,
      ))
    ).toList();
    
    _slideController.forward();
    
    // تأخير ظهور العناصر
    for (int i = 0; i < _itemControllers.length; i++) {
      Future.delayed(Duration(milliseconds: 200 + (i * 50)), () {
        if (mounted) _itemControllers[i].forward();
      });
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    for (final controller in _itemControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _slideController,
        ..._itemControllers,
      ]),
      builder: (context, child) {
        return SlideTransition(
          position: _slideAnimation,
          child: Container(
            width: widget.width,
            decoration: BoxDecoration(
              color: widget.backgroundColor ?? Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(25)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 0,
                  offset: const Offset(5, 0),
                ),
              ],
            ),
            child: Column(
              children: [
                widget.header,
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: widget.items.length,
                    itemBuilder: (context, index) => _buildDrawerItem(index),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDrawerItem(int index) {
    final item = widget.items[index];
    
    return ScaleTransition(
      scale: _itemAnimations[index],
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: item.isSelected 
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: item.isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item.icon,
              color: item.isSelected
                  ? Colors.white
                  : Theme.of(context).colorScheme.primary,
              size: 20,
            ),
          ),
          title: Text(
            item.title,
            style: TextStyle(
              fontWeight: item.isSelected ? FontWeight.w600 : FontWeight.w500,
              color: item.isSelected 
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
          subtitle: item.subtitle != null
              ? Text(
                  item.subtitle!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                )
              : null,
          onTap: () {
            HapticFeedback.lightImpact();
            item.onTap?.call();
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}


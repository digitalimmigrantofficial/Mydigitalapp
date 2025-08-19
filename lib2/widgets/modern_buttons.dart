import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'dart:ui';
class ModernButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final double? elevation;
  final bool isLoading;
  final bool enableRipple;
  final bool enableGlow;
  final List<Color>? gradientColors;
  final ModernButtonStyle style;

  const ModernButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.padding,
    this.borderRadius,
    this.elevation,
    this.isLoading = false,
    this.enableRipple = true,
    this.enableGlow = false,
    this.gradientColors,
    this.style = ModernButtonStyle.filled,
  });

  @override
  State<ModernButton> createState() => _ModernButtonState();
}

enum ModernButtonStyle {
  filled,
  outlined,
  text,
  gradient,
  glass,
  neumorphic,
}

class _ModernButtonState extends State<ModernButton>
    with TickerProviderStateMixin {
  late AnimationController _hoverController;
  late AnimationController _pressController;
  late AnimationController _glowController;
  late AnimationController _loadingController;
  
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _rotationAnimation;
  
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _loadingController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutCubic,
    ));
    
    _elevationAnimation = Tween<double>(
      begin: widget.elevation ?? 4,
      end: (widget.elevation ?? 4) * 1.5,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutCubic,
    ));
    
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));
    
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _loadingController,
      curve: Curves.linear,
    ));
    
    if (widget.enableGlow) {
      _glowController.repeat(reverse: true);
    }
    
    if (widget.isLoading) {
      _loadingController.repeat();
    }
  }

  @override
  void didUpdateWidget(ModernButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading != oldWidget.isLoading) {
      if (widget.isLoading) {
        _loadingController.repeat();
      } else {
        _loadingController.stop();
        _loadingController.reset();
      }
    }
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _pressController.dispose();
    _glowController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _pressController.forward();
    HapticFeedback.lightImpact();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _pressController.reverse();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _pressController.reverse();
  }

  void _onHover(bool isHovered) {
    setState(() => _isHovered = isHovered);
    if (isHovered) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _hoverController,
        _pressController,
        _glowController,
        _loadingController,
      ]),
      builder: (context, child) {
        return MouseRegion(
          onEnter: (_) => _onHover(true),
          onExit: (_) => _onHover(false),
          child: GestureDetector(
            onTapDown: widget.onPressed != null ? _onTapDown : null,
            onTapUp: widget.onPressed != null ? _onTapUp : null,
            onTapCancel: widget.onPressed != null ? _onTapCancel : null,
            onTap: widget.onPressed != null && !widget.isLoading 
                ? widget.onPressed 
                : null,
            child: Transform.scale(
              scale: _scaleAnimation.value * (1.0 - (_pressController.value * 0.05)),
              child: _buildButtonByStyle(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildButtonByStyle() {
    switch (widget.style) {
      case ModernButtonStyle.filled:
        return _buildFilledButton();
      case ModernButtonStyle.outlined:
        return _buildOutlinedButton();
      case ModernButtonStyle.text:
        return _buildTextButton();
      case ModernButtonStyle.gradient:
        return _buildGradientButton();
      case ModernButtonStyle.glass:
        return _buildGlassButton();
      case ModernButtonStyle.neumorphic:
        return _buildNeumorphicButton();
    }
  }

  Widget _buildFilledButton() {
    return Container(
      padding: widget.padding ?? const EdgeInsets.symmetric(
        horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Theme.of(context).colorScheme.primary,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.3),
            blurRadius: _elevationAnimation.value * 2,
            spreadRadius: _elevationAnimation.value * 0.5,
            offset: Offset(0, _elevationAnimation.value),
          ),
          if (widget.enableGlow)
            BoxShadow(
              color: (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                  .withOpacity(_glowAnimation.value * 0.5),
              blurRadius: 20,
              spreadRadius: 2,
            ),
        ],
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildOutlinedButton() {
    return Container(
      padding: widget.padding ?? const EdgeInsets.symmetric(
        horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: _isHovered 
            ? (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.1)
            : Colors.transparent,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
        border: Border.all(
          color: widget.backgroundColor ?? Theme.of(context).colorScheme.primary,
          width: 2,
        ),
        boxShadow: _isHovered ? [
          BoxShadow(
            color: (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.2),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ] : null,
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildTextButton() {
    return Container(
      padding: widget.padding ?? const EdgeInsets.symmetric(
        horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _isHovered 
            ? (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.1)
            : Colors.transparent,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildGradientButton() {
    return Container(
      padding: widget.padding ?? const EdgeInsets.symmetric(
        horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.gradientColors ?? [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
        borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (widget.gradientColors?.first ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.3),
            blurRadius: _elevationAnimation.value * 2,
            spreadRadius: _elevationAnimation.value * 0.5,
            offset: Offset(0, _elevationAnimation.value),
          ),
        ],
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildGlassButton() {
    return ClipRRect(
      borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: widget.padding ?? const EdgeInsets.symmetric(
            horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.2),
            borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: _buildButtonContent(),
        ),
      ),
    );
  }

  Widget _buildNeumorphicButton() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = Theme.of(context).colorScheme.surface;
    
    return Container(
      padding: widget.padding ?? const EdgeInsets.symmetric(
        horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
        boxShadow: _isPressed ? [] : [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.shade300,
            offset: const Offset(4, 4),
            blurRadius: 8,
          ),
          BoxShadow(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.white,
            offset: const Offset(-4, -4),
            blurRadius: 8,
          ),
        ],
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildButtonContent() {
    final textColor = widget.foregroundColor ?? 
        (widget.style == ModernButtonStyle.outlined || widget.style == ModernButtonStyle.text
            ? Theme.of(context).colorScheme.primary
            : Colors.white);

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          )
        else if (widget.icon != null)
          Icon(
            widget.icon,
            color: textColor,
            size: 20,
          ),
        
        if ((widget.icon != null || widget.isLoading) && widget.text.isNotEmpty)
          const SizedBox(width: 8),
        
        if (widget.text.isNotEmpty)
          Text(
            widget.text,
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

class FloatingActionButtonModern extends StatefulWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double size;
  final bool enablePulse;
  final bool enableRotation;

  const FloatingActionButtonModern({
    super.key,
    this.onPressed,
    required this.icon,
    this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.size = 56,
    this.enablePulse = false,
    this.enableRotation = false,
  });

  @override
  State<FloatingActionButtonModern> createState() => _FloatingActionButtonModernState();
}

class _FloatingActionButtonModernState extends State<FloatingActionButtonModern>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotationController;
  late AnimationController _pressController;
  
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.25,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.easeInOut,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _pressController,
      curve: Curves.easeInOut,
    ));
    
    if (widget.enablePulse) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotationController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _pressController.forward();
    if (widget.enableRotation) {
      _rotationController.forward();
    }
    HapticFeedback.mediumImpact();
  }

  void _onTapUp(TapUpDetails details) {
    _pressController.reverse();
    if (widget.enableRotation) {
      _rotationController.reverse();
    }
  }

  void _onTapCancel() {
    _pressController.reverse();
    if (widget.enableRotation) {
      _rotationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _pulseController,
        _rotationController,
        _pressController,
      ]),
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value * _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value * 2 * math.pi,
            child: GestureDetector(
              onTapDown: widget.onPressed != null ? _onTapDown : null,
              onTapUp: widget.onPressed != null ? _onTapUp : null,
              onTapCancel: widget.onPressed != null ? _onTapCancel : null,
              onTap: widget.onPressed,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.backgroundColor ?? Theme.of(context).colorScheme.primary,
                      (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                          .withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(widget.size / 2),
                  boxShadow: [
                    BoxShadow(
                      color: (widget.backgroundColor ?? Theme.of(context).colorScheme.primary)
                          .withOpacity(0.3),
                      blurRadius: 12,
                      spreadRadius: 2,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  widget.icon,
                  color: widget.foregroundColor ?? Colors.white,
                  size: widget.size * 0.4,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}


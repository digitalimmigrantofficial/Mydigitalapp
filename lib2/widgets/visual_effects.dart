import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

class AnimatedGradientBackground extends StatefulWidget {
  final List<Color> colors;
  final Duration duration;
  final Widget? child;

  const AnimatedGradientBackground({
    super.key,
    required this.colors,
    this.duration = const Duration(seconds: 4),
    this.child,
  });

  @override
  State<AnimatedGradientBackground> createState() => _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.colors,
              transform: GradientRotation(_animation.value * 2 * math.pi),
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

class ParallaxBackground extends StatefulWidget {
  final Widget child;
  final String? backgroundImage;
  final Color? backgroundColor;
  final double parallaxFactor;

  const ParallaxBackground({
    super.key,
    required this.child,
    this.backgroundImage,
    this.backgroundColor,
    this.parallaxFactor = 0.5,
  });

  @override
  State<ParallaxBackground> createState() => _ParallaxBackgroundState();
}

class _ParallaxBackgroundState extends State<ParallaxBackground> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      setState(() {
        _scrollOffset = _scrollController.offset;
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background layer with parallax effect
        Positioned.fill(
          child: Transform.translate(
            offset: Offset(0, _scrollOffset * widget.parallaxFactor),
            child: Container(
              decoration: BoxDecoration(
                color: widget.backgroundColor,
                image: widget.backgroundImage != null
                    ? DecorationImage(
                        image: AssetImage(widget.backgroundImage!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
            ),
          ),
        ),
        // Content layer
        SingleChildScrollView(
          controller: _scrollController,
          child: widget.child,
        ),
      ],
    );
  }
}

class GlassmorphismContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final Color? color;
  final BorderRadius? borderRadius;
  final Border? border;

  const GlassmorphismContainer({
    super.key,
    required this.child,
    this.blur = 10,
    this.opacity = 0.1,
    this.color,
    this.borderRadius,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: (color ?? Colors.white).withOpacity(opacity),
            borderRadius: borderRadius ?? BorderRadius.circular(16),
            border: border ?? Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class MorphingShape extends StatefulWidget {
  final Duration duration;
  final List<BorderRadius> shapes;
  final Color color;
  final double width;
  final double height;

  const MorphingShape({
    super.key,
    this.duration = const Duration(seconds: 3),
    required this.shapes,
    required this.color,
    this.width = 100,
    this.height = 100,
  });

  @override
  State<MorphingShape> createState() => _MorphingShapeState();
}

class _MorphingShapeState extends State<MorphingShape>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _currentShapeIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _currentShapeIndex = (_currentShapeIndex + 1) % widget.shapes.length;
        });
        _controller.reset();
        _controller.forward();
      }
    });
    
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
      animation: _animation,
      builder: (context, child) {
        final currentShape = widget.shapes[_currentShapeIndex];
        final nextShape = widget.shapes[(_currentShapeIndex + 1) % widget.shapes.length];
        
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.lerp(currentShape, nextShape, _animation.value),
          ),
        );
      },
    );
  }
}

class FloatingActionBubble extends StatefulWidget {
  final List<FloatingBubbleItem> items;
  final Widget mainButton;
  final Color? backgroundColor;
  final double spacing;

  const FloatingActionBubble({
    super.key,
    required this.items,
    required this.mainButton,
    this.backgroundColor,
    this.spacing = 60,
  });

  @override
  State<FloatingActionBubble> createState() => _FloatingActionBubbleState();
}

class FloatingBubbleItem {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color? color;

  const FloatingBubbleItem({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
  });
}

class _FloatingActionBubbleState extends State<FloatingActionBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<Offset>> _offsetAnimations;
  late Animation<double> _scaleAnimation;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    
    _offsetAnimations = List.generate(widget.items.length, (index) {
      final angle = (index * 2 * math.pi) / widget.items.length - math.pi / 2;
      return Tween<Offset>(
        begin: Offset.zero,
        end: Offset(
          math.cos(angle) * widget.spacing,
          math.sin(angle) * widget.spacing,
        ),
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isOpen = !_isOpen;
      _isOpen ? _controller.forward() : _controller.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Background overlay
        if (_isOpen)
          GestureDetector(
            onTap: _toggle,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black.withOpacity(0.3),
            ),
          ),
        
        // Floating action items
        ...List.generate(widget.items.length, (index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.translate(
                offset: _offsetAnimations[index].value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: FloatingActionButton(
                    mini: true,
                    heroTag: 'fab_$index',
                    backgroundColor: widget.items[index].color ?? 
                        Theme.of(context).colorScheme.secondary,
                    onPressed: () {
                      widget.items[index].onPressed();
                      _toggle();
                    },
                    child: Icon(widget.items[index].icon),
                  ),
                ),
              );
            },
          );
        }),
        
        // Main button
        GestureDetector(
          onTap: _toggle,
          child: AnimatedRotation(
            turns: _isOpen ? 0.125 : 0,
            duration: const Duration(milliseconds: 300),
            child: widget.mainButton,
          ),
        ),
      ],
    );
  }
}

class LiquidSwipe extends StatefulWidget {
  final List<Widget> pages;
  final Color waveColor;
  final Function(int)? onPageChanged;

  const LiquidSwipe({
    super.key,
    required this.pages,
    this.waveColor = Colors.blue,
    this.onPageChanged,
  });

  @override
  State<LiquidSwipe> createState() => _LiquidSwipeState();
}

class _LiquidSwipeState extends State<LiquidSwipe>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _currentPage = 0;
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dx;
      _dragOffset = _dragOffset.clamp(-200.0, 200.0);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_dragOffset.abs() > 100) {
      if (_dragOffset > 0 && _currentPage > 0) {
        _previousPage();
      } else if (_dragOffset < 0 && _currentPage < widget.pages.length - 1) {
        _nextPage();
      }
    }
    setState(() {
      _dragOffset = 0;
    });
  }

  void _nextPage() {
    if (_currentPage < widget.pages.length - 1) {
      setState(() {
        _currentPage++;
      });
      widget.onPageChanged?.call(_currentPage);
      _controller.forward().then((_) => _controller.reset());
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      setState(() {
        _currentPage--;
      });
      widget.onPageChanged?.call(_currentPage);
      _controller.forward().then((_) => _controller.reset());
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Stack(
        children: [
          // Current page
          widget.pages[_currentPage],
          
          // Liquid wave effect
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return CustomPaint(
                painter: LiquidWavePainter(
                  _animation.value,
                  _dragOffset,
                  widget.waveColor,
                ),
                size: Size.infinite,
              );
            },
          ),
        ],
      ),
    );
  }
}

class LiquidWavePainter extends CustomPainter {
  final double animationValue;
  final double dragOffset;
  final Color color;

  LiquidWavePainter(this.animationValue, this.dragOffset, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (dragOffset == 0) return;

    final paint = Paint()
      ..color = color.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final path = Path();
    final waveHeight = size.height * 0.1;
    final waveWidth = dragOffset.abs() * 2;

    if (dragOffset > 0) {
      // Wave from left
      path.moveTo(0, 0);
      path.lineTo(waveWidth, 0);
      
      for (double y = 0; y <= size.height; y += 10) {
        final x = waveWidth * math.sin((y / size.height) * 2 * math.pi) * 0.3;
        path.lineTo(waveWidth + x, y);
      }
      
      path.lineTo(0, size.height);
      path.close();
    } else {
      // Wave from right
      path.moveTo(size.width, 0);
      path.lineTo(size.width - waveWidth, 0);
      
      for (double y = 0; y <= size.height; y += 10) {
        final x = waveWidth * math.sin((y / size.height) * 2 * math.pi) * 0.3;
        path.lineTo(size.width - waveWidth - x, y);
      }
      
      path.lineTo(size.width, size.height);
      path.close();
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class NeonGlow extends StatefulWidget {
  final Widget child;
  final Color glowColor;
  final double glowRadius;
  final Duration duration;

  const NeonGlow({
    super.key,
    required this.child,
    required this.glowColor,
    this.glowRadius = 20,
    this.duration = const Duration(milliseconds: 2000),
  });

  @override
  State<NeonGlow> createState() => _NeonGlowState();
}

class _NeonGlowState extends State<NeonGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(begin: 0.5, end: 1.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: widget.glowColor.withOpacity(_animation.value * 0.8),
                blurRadius: widget.glowRadius * _animation.value,
                spreadRadius: widget.glowRadius * 0.3 * _animation.value,
              ),
              BoxShadow(
                color: widget.glowColor.withOpacity(_animation.value * 0.4),
                blurRadius: widget.glowRadius * 2 * _animation.value,
                spreadRadius: widget.glowRadius * 0.6 * _animation.value,
              ),
            ],
          ),
          child: widget.child,
        );
      },
    );
  }
}


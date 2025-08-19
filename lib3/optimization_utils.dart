import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_logger.dart';
import '../performance/performance_monitor.dart';

class OptimizationUtils {
  OptimizationUtils._();

  // تحسين الصور
  static Widget optimizedImage({
    required String imagePath,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    bool enableMemoryCache = true,
  }) {
    return RepaintBoundary(
      child: Image.asset(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: width?.toInt(),
        cacheHeight: height?.toInt(),
        errorBuilder: (context, error, stackTrace) {
          AppLogger.error('Failed to load image: $imagePath', error: error);
          return Container(
            width: width,
            height: height,
            color: Colors.grey[300],
            child: const Icon(Icons.broken_image),
          );
        },
      ),
    );
  }

  // تحسين الرسوم المتحركة
  static Widget optimizedAnimatedBuilder({
    required Animation<double> animation,
    required Widget Function(BuildContext, Widget?) builder,
    Widget? child,
  }) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: animation,
        builder: builder,
        child: child,
      ),
    );
  }

  // تحسين القوائم الكبيرة
  static Widget optimizedListView<T>({
    required List<T> items,
    required Widget Function(BuildContext, T, int) itemBuilder,
    ScrollController? controller,
    EdgeInsets? padding,
    bool shrinkWrap = false,
    ScrollPhysics? physics,
  }) {
    return ListView.builder(
      controller: controller,
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: items.length,
      itemBuilder: (context, index) {
        return RepaintBoundary(
          key: ValueKey('item_$index'),
          child: itemBuilder(context, items[index], index),
        );
      },
    );
  }

  // تحسين الشبكات
  static Widget optimizedGridView<T>({
    required List<T> items,
    required Widget Function(BuildContext, T, int) itemBuilder,
    required int crossAxisCount,
    double crossAxisSpacing = 0,
    double mainAxisSpacing = 0,
    double childAspectRatio = 1.0,
    EdgeInsets? padding,
    ScrollController? controller,
  }) {
    return GridView.builder(
      controller: controller,
      padding: padding,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: crossAxisSpacing,
        mainAxisSpacing: mainAxisSpacing,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return RepaintBoundary(
          key: ValueKey('grid_item_$index'),
          child: itemBuilder(context, items[index], index),
        );
      },
    );
  }

  // تحسين النصوص الطويلة
  static Widget optimizedText(
    String text, {
    TextStyle? style,
    int? maxLines,
    TextOverflow? overflow,
    TextAlign? textAlign,
    bool selectable = false,
  }) {
    final widget = selectable
        ? SelectableText(
            text,
            style: style,
            maxLines: maxLines,
            textAlign: textAlign,
          )
        : Text(
            text,
            style: style,
            maxLines: maxLines,
            overflow: overflow,
            textAlign: textAlign,
          );

    return RepaintBoundary(child: widget);
  }

  // تحسين الأزرار
  static Widget optimizedButton({
    required VoidCallback? onPressed,
    required Widget child,
    ButtonStyle? style,
    bool enableFeedback = true,
  }) {
    return RepaintBoundary(
      child: ElevatedButton(
        onPressed: onPressed == null
            ? null
            : () {
                if (enableFeedback) {
                  HapticFeedback.lightImpact();
                }
                onPressed();
              },
        style: style,
        child: child,
      ),
    );
  }

  // تحسين التحميل المؤجل
  static Widget lazyBuilder({
    required Widget Function() builder,
    Widget? placeholder,
  }) {
    return Builder(
      builder: (context) {
        return FutureBuilder<Widget>(
          future: Future.microtask(builder),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return snapshot.data!;
            }
            return placeholder ?? const SizedBox.shrink();
          },
        );
      },
    );
  }

  // تحسين الذاكرة للصور
  static void optimizeImageCache() {
    // تحديد حجم ذاكرة التخزين المؤقت للصور
    PaintingBinding.instance.imageCache.maximumSize = 100;
    PaintingBinding.instance.imageCache.maximumSizeBytes = 50 << 20; // 50 MB
    
    AppLogger.info('Image cache optimized');
  }

  // تنظيف الذاكرة
  static void clearImageCache() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    AppLogger.info('Image cache cleared');
  }

  // تحسين الرسوم المتحركة للأداء
  static AnimationController optimizedAnimationController({
    required Duration duration,
    required TickerProvider vsync,
    double? value,
    Duration? reverseDuration,
  }) {
    return AnimationController(
      duration: duration,
      reverseDuration: reverseDuration,
      vsync: vsync,
      value: value,
    );
  }

  // تحسين التمرير
  static ScrollController optimizedScrollController({
    double initialScrollOffset = 0.0,
    bool keepScrollOffset = true,
  }) {
    return ScrollController(
      initialScrollOffset: initialScrollOffset,
      keepScrollOffset: keepScrollOffset,
    );
  }

  // تحسين النماذج
  static Widget optimizedForm({
    required GlobalKey<FormState> formKey,
    required List<Widget> children,
    AutovalidateMode? autovalidateMode,
  }) {
    return RepaintBoundary(
      child: Form(
        key: formKey,
        autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
        child: Column(
          children: children
              .map((child) => RepaintBoundary(child: child))
              .toList(),
        ),
      ),
    );
  }

  // تحسين الحالة المحلية
  static T useOptimizedState<T>(
    T initialValue,
    StateSetter setState,
  ) {
    return initialValue;
  }

  // تحسين العمليات غير المتزامنة
  static Future<T> optimizedAsyncOperation<T>({
    required Future<T> Function() operation,
    Duration? timeout,
    String? debugName,
  }) async {
    final monitor = PerformanceMonitor();
    
    if (debugName != null) {
      monitor.startTimer(debugName);
    }
    
    try {
      final future = operation();
      
      if (timeout != null) {
        return await future.timeout(timeout);
      }
      
      return await future;
    } finally {
      if (debugName != null) {
        monitor.stopTimer(debugName);
      }
    }
  }

  // تحسين البناء الشرطي
  static Widget conditionalBuilder({
    required bool condition,
    required Widget Function() trueBuilder,
    Widget Function()? falseBuilder,
  }) {
    return Builder(
      builder: (context) {
        if (condition) {
          return RepaintBoundary(child: trueBuilder());
        } else if (falseBuilder != null) {
          return RepaintBoundary(child: falseBuilder());
        }
        return const SizedBox.shrink();
      },
    );
  }

  // تحسين الاستماع للتغييرات
  static Widget optimizedListener<T extends Listenable>({
    required T listenable,
    required Widget Function(BuildContext) builder,
  }) {
    return AnimatedBuilder(
      animation: listenable,
      builder: (context, child) => RepaintBoundary(
        child: builder(context),
      ),
    );
  }

  // تحسين الشاشات الكبيرة
  static Widget responsiveBuilder({
    required Widget Function(BuildContext, BoxConstraints) builder,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return RepaintBoundary(
          child: builder(context, constraints),
        );
      },
    );
  }

  // تحسين التخزين المؤقت للبيانات
  static Map<String, dynamic> _cache = {};
  
  static T? getCachedData<T>(String key) {
    return _cache[key] as T?;
  }
  
  static void setCachedData<T>(String key, T data) {
    _cache[key] = data;
    
    // تنظيف الذاكرة إذا أصبحت كبيرة جداً
    if (_cache.length > 100) {
      _cache.clear();
      AppLogger.info('Cache cleared due to size limit');
    }
  }
  
  static void clearCache() {
    _cache.clear();
    AppLogger.info('Cache cleared manually');
  }

  // تحسين الشبكة
  static Future<T> optimizedNetworkCall<T>({
    required Future<T> Function() networkCall,
    Duration timeout = const Duration(seconds: 30),
    int retries = 3,
    String? cacheKey,
  }) async {
    // التحقق من الذاكرة المؤقتة أولاً
    if (cacheKey != null) {
      final cached = getCachedData<T>(cacheKey);
      if (cached != null) {
        AppLogger.debug('Returning cached data for: $cacheKey');
        return cached;
      }
    }

    Exception? lastException;
    
    for (int attempt = 0; attempt < retries; attempt++) {
      try {
        final result = await networkCall().timeout(timeout);
        
        // حفظ في الذاكرة المؤقتة
        if (cacheKey != null) {
          setCachedData(cacheKey, result);
        }
        
        return result;
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        AppLogger.warning('Network call attempt ${attempt + 1} failed: $e');
        
        if (attempt < retries - 1) {
          await Future.delayed(Duration(seconds: attempt + 1));
        }
      }
    }
    
    throw lastException ?? Exception('Network call failed after $retries attempts');
  }
}


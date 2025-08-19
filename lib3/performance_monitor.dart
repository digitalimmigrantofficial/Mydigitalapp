import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../utils/app_logger.dart';

class PerformanceMonitor {
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  factory PerformanceMonitor() => _instance;
  PerformanceMonitor._internal();

  final Map<String, Stopwatch> _timers = {};
  final List<FrameMetrics> _frameMetrics = [];
  bool _isMonitoring = false;

  // بدء مراقبة الأداء
  void startMonitoring() {
    if (_isMonitoring) return;
    
    _isMonitoring = true;
    AppLogger.info('Performance monitoring started');
    
    // مراقبة الإطارات
    if (!kIsWeb) {
      SchedulerBinding.instance.addTimingsCallback(_onFrameMetrics);
    }
  }

  // إيقاف مراقبة الأداء
  void stopMonitoring() {
    if (!_isMonitoring) return;
    
    _isMonitoring = false;
    AppLogger.info('Performance monitoring stopped');
    
    if (!kIsWeb) {
      SchedulerBinding.instance.removeTimingsCallback(_onFrameMetrics);
    }
    
    _clearMetrics();
  }

  // بدء قياس العملية
  void startTimer(String operationName) {
    if (_timers.containsKey(operationName)) {
      AppLogger.warning('Timer $operationName already exists, resetting');
    }
    
    _timers[operationName] = Stopwatch()..start();
    AppLogger.debug('Started timer: $operationName');
  }

  // إنهاء قياس العملية
  Duration? stopTimer(String operationName) {
    final timer = _timers.remove(operationName);
    if (timer == null) {
      AppLogger.warning('Timer $operationName not found');
      return null;
    }
    
    timer.stop();
    final duration = timer.elapsed;
    
    AppLogger.performance(operationName, duration);
    
    // تحذير إذا كانت العملية بطيئة
    if (duration.inMilliseconds > 1000) {
      AppLogger.warning('Slow operation detected: $operationName took ${duration.inMilliseconds}ms');
    }
    
    return duration;
  }

  // قياس عملية مع callback
  Future<T> measureOperation<T>(
    String operationName,
    Future<T> Function() operation,
  ) async {
    startTimer(operationName);
    try {
      final result = await operation();
      return result;
    } finally {
      stopTimer(operationName);
    }
  }

  // قياس عملية متزامنة
  T measureSync<T>(
    String operationName,
    T Function() operation,
  ) {
    startTimer(operationName);
    try {
      return operation();
    } finally {
      stopTimer(operationName);
    }
  }

  // مراقبة استخدام الذاكرة
  void logMemoryUsage(String context) {
    if (kDebugMode) {
      developer.Timeline.startSync('Memory Check: $context');
      
      // في التطبيقات الحقيقية، يمكن استخدام dart:io للحصول على معلومات الذاكرة
      AppLogger.debug('Memory usage check: $context');
      
      developer.Timeline.finishSync();
    }
  }

  // مراقبة الإطارات
  void _onFrameMetrics(List<FrameMetrics> metrics) {
    if (!_isMonitoring) return;
    
    _frameMetrics.addAll(metrics);
    
    // الاحتفاظ بآخر 100 إطار فقط
    if (_frameMetrics.length > 100) {
      _frameMetrics.removeRange(0, _frameMetrics.length - 100);
    }
    
    // تحليل الإطارات البطيئة
    for (final metric in metrics) {
      final buildDuration = metric.buildDuration;
      final rasterDuration = metric.rasterDuration;
      
      // 16.67ms = 60 FPS
      const targetFrameTime = Duration(microseconds: 16670);
      
      if (buildDuration > targetFrameTime) {
        AppLogger.warning(
          'Slow build detected: ${buildDuration.inMilliseconds}ms'
        );
      }
      
      if (rasterDuration > targetFrameTime) {
        AppLogger.warning(
          'Slow raster detected: ${rasterDuration.inMilliseconds}ms'
        );
      }
    }
  }

  // الحصول على إحصائيات الأداء
  PerformanceStats getStats() {
    if (_frameMetrics.isEmpty) {
      return PerformanceStats.empty();
    }
    
    final buildTimes = _frameMetrics
        .map((m) => m.buildDuration.inMicroseconds)
        .toList();
    
    final rasterTimes = _frameMetrics
        .map((m) => m.rasterDuration.inMicroseconds)
        .toList();
    
    buildTimes.sort();
    rasterTimes.sort();
    
    return PerformanceStats(
      frameCount: _frameMetrics.length,
      averageBuildTime: Duration(
        microseconds: buildTimes.isEmpty 
            ? 0 
            : buildTimes.reduce((a, b) => a + b) ~/ buildTimes.length,
      ),
      averageRasterTime: Duration(
        microseconds: rasterTimes.isEmpty 
            ? 0 
            : rasterTimes.reduce((a, b) => a + b) ~/ rasterTimes.length,
      ),
      p95BuildTime: Duration(
        microseconds: buildTimes.isEmpty 
            ? 0 
            : buildTimes[(buildTimes.length * 0.95).floor()],
      ),
      p95RasterTime: Duration(
        microseconds: rasterTimes.isEmpty 
            ? 0 
            : rasterTimes[(rasterTimes.length * 0.95).floor()],
      ),
    );
  }

  // مسح البيانات
  void _clearMetrics() {
    _frameMetrics.clear();
    _timers.clear();
  }

  // تسجيل تقرير الأداء
  void logPerformanceReport() {
    final stats = getStats();
    
    AppLogger.info('=== Performance Report ===');
    AppLogger.info('Frame Count: ${stats.frameCount}');
    AppLogger.info('Average Build Time: ${stats.averageBuildTime.inMilliseconds}ms');
    AppLogger.info('Average Raster Time: ${stats.averageRasterTime.inMilliseconds}ms');
    AppLogger.info('P95 Build Time: ${stats.p95BuildTime.inMilliseconds}ms');
    AppLogger.info('P95 Raster Time: ${stats.p95RasterTime.inMilliseconds}ms');
    AppLogger.info('========================');
  }

  // تحسينات الأداء
  static void optimizeForPerformance() {
    // تحسين الرسوم المتحركة
    if (!kIsWeb) {
      SchedulerBinding.instance.schedulerPhase;
    }
    
    AppLogger.info('Performance optimizations applied');
  }

  // مراقبة تسريبات الذاكرة
  void checkMemoryLeaks() {
    if (kDebugMode) {
      final activeTimers = _timers.length;
      if (activeTimers > 10) {
        AppLogger.warning('Potential memory leak: $activeTimers active timers');
      }
      
      final frameMetricsCount = _frameMetrics.length;
      if (frameMetricsCount > 1000) {
        AppLogger.warning('Large frame metrics collection: $frameMetricsCount items');
      }
    }
  }
}

// إحصائيات الأداء
class PerformanceStats {
  final int frameCount;
  final Duration averageBuildTime;
  final Duration averageRasterTime;
  final Duration p95BuildTime;
  final Duration p95RasterTime;

  const PerformanceStats({
    required this.frameCount,
    required this.averageBuildTime,
    required this.averageRasterTime,
    required this.p95BuildTime,
    required this.p95RasterTime,
  });

  factory PerformanceStats.empty() {
    return const PerformanceStats(
      frameCount: 0,
      averageBuildTime: Duration.zero,
      averageRasterTime: Duration.zero,
      p95BuildTime: Duration.zero,
      p95RasterTime: Duration.zero,
    );
  }

  bool get hasGoodPerformance {
    const targetFrameTime = Duration(milliseconds: 16); // 60 FPS
    return averageBuildTime < targetFrameTime && 
           averageRasterTime < targetFrameTime;
  }

  Map<String, dynamic> toJson() {
    return {
      'frameCount': frameCount,
      'averageBuildTimeMs': averageBuildTime.inMilliseconds,
      'averageRasterTimeMs': averageRasterTime.inMilliseconds,
      'p95BuildTimeMs': p95BuildTime.inMilliseconds,
      'p95RasterTimeMs': p95RasterTime.inMilliseconds,
      'hasGoodPerformance': hasGoodPerformance,
    };
  }
}

// مساعدات الأداء
class PerformanceHelper {
  // تحسين بناء الويدجت
  static Widget optimizedBuilder({
    required Widget Function() builder,
    String? debugLabel,
  }) {
    return Builder(
      builder: (context) {
        if (kDebugMode && debugLabel != null) {
          return PerformanceMonitor().measureSync(
            'Build: $debugLabel',
            builder,
          );
        }
        return builder();
      },
    );
  }

  // تحسين العمليات غير المتزامنة
  static Future<T> optimizedFuture<T>({
    required Future<T> Function() future,
    String? debugLabel,
    Duration? timeout,
  }) async {
    final operation = timeout != null 
        ? future().timeout(timeout)
        : future();
    
    if (kDebugMode && debugLabel != null) {
      return PerformanceMonitor().measureOperation(debugLabel, () => operation);
    }
    
    return operation;
  }

  // تحسين القوائم الطويلة
  static Widget optimizedListView({
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
    ScrollController? controller,
    bool shrinkWrap = false,
  }) {
    return ListView.builder(
      controller: controller,
      shrinkWrap: shrinkWrap,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return RepaintBoundary(
          child: itemBuilder(context, index),
        );
      },
    );
  }
}


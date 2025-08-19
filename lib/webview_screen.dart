import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'animated_widgets.dart';
import 'app_state.dart';
import 'responsive.dart';

class WebViewScreen extends ConsumerStatefulWidget {
  final int index;

  const WebViewScreen({
    Key? key,
    required this.index,
  }) : super(key: key);

  @override
  ConsumerState<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends ConsumerState<WebViewScreen> {
  late WebViewController _controller;
  bool _isLoading = true;
  double _progress = 0.0;
  String _currentUrl = '';
  String _title = '';

  final List<String> _defaultUrls = [
    'https://your-website.com',
    'https://library.your-website.com',
    'https://courses.your-website.com',
    'https://exams.your-website.com',
    'https://profile.your-website.com',
  ];

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    final url = widget.index < _defaultUrls.length 
        ? _defaultUrls[widget.index] 
        : _defaultUrls[0];

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Theme.of(context).colorScheme.surface)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            setState(() {
              _progress = progress / 100.0;
            });
            ref.read(webViewProvider.notifier).updateLoadingProgress(
              widget.index, 
              progress / 100.0,
            );
          },
          onPageStarted: (url) {
            setState(() {
              _isLoading = true;
              _currentUrl = url;
            });
            ref.read(webViewProvider.notifier).updateUrl(widget.index, url);
            ref.read(webViewProvider.notifier).updateLoadingState(widget.index, true);
          },
          onPageFinished: (url) {
            setState(() {
              _isLoading = false;
              _currentUrl = url;
            });
            ref.read(webViewProvider.notifier).updateLoadingState(widget.index, false);
            _updateTitle();
          },
          onWebResourceError: (error) {
            _showErrorDialog(error.description);
          },
        ),
      )
      ..loadRequest(Uri.parse(url));
  }

  Future<void> _updateTitle() async {
    try {
      final title = await _controller.getTitle();
      if (title != null && title.isNotEmpty) {
        setState(() {
          _title = title;
        });
        ref.read(webViewProvider.notifier).updateTitle(widget.index, title);
      }
    } catch (e) {
      // Handle error silently
    }
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خطأ في التحميل'),
        content: Text(error),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('موافق'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              _controller.reload();
            },
            child: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final connectivity = ref.watch(connectivityProvider);

    return Scaffold(
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          // Connectivity Banner
          connectivity.when(
            data: (state) => ConnectivityBanner(
              isConnected: state == ConnectivityState.connected,
              onRetry: () {
                ref.refresh(connectivityProvider);
                _controller.reload();
              },
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          // Progress Indicator
          if (_isLoading)
            ModernProgressIndicator(
              value: _progress,
              height: 3,
            ),

          // WebView Content
          Expanded(
            child: ResponsiveBuilder(
              mobile: _buildWebViewContent(),
              tablet: _buildWebViewContent(),
              desktop: _buildWebViewContent(),
            ),
          ),
        ],
      ),

      // Bottom Action Bar
      bottomNavigationBar: _buildBottomActionBar(context),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: const Icon(Icons.arrow_back_rounded),
        tooltip: 'العودة',
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _title.isNotEmpty ? _title : 'جارٍ التحميل...',
            style: Theme.of(context).textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (_currentUrl.isNotEmpty)
            Text(
              _currentUrl,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: _controller.reload,
          icon: _isLoading 
              ? PulsingIcon(
                  icon: Icons.refresh_rounded,
                  size: 24,
                  duration: const Duration(seconds: 1),
                )
              : const Icon(Icons.refresh_rounded),
          tooltip: 'إعادة تحميل',
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: _handleMenuSelection,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'home',
              child: Row(
                children: [
                  Icon(Icons.home_rounded),
                  SizedBox(width: 8),
                  Text('الصفحة الرئيسية'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'share',
              child: Row(
                children: [
                  Icon(Icons.share_rounded),
                  SizedBox(width: 8),
                  Text('مشاركة'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'copy',
              child: Row(
                children: [
                  Icon(Icons.copy_rounded),
                  SizedBox(width: 8),
                  Text('نسخ الرابط'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWebViewContent() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: WebViewWidget(controller: _controller),
    ).animate()
      .fadeIn(duration: 600.ms)
      .scale(begin: const Offset(0.95, 0.95), duration: 600.ms);
  }

  Widget _buildBottomActionBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.responsivePadding,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'السابق',
            onPressed: () => _controller.goBack(),
          ),
          _buildActionButton(
            icon: Icons.arrow_forward_rounded,
            tooltip: 'التالي',
            onPressed: () => _controller.goForward(),
          ),
          _buildActionButton(
            icon: Icons.home_rounded,
            tooltip: 'الرئيسية',
            onPressed: () => context.go('/home'),
          ),
          _buildActionButton(
            icon: Icons.search_rounded,
            tooltip: 'بحث',
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
    ).animate()
      .fadeIn(duration: 800.ms, delay: 200.ms)
      .slideY(begin: 1, end: 0, duration: 600.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildActionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  void _handleMenuSelection(String value) async {
    switch (value) {
      case 'home':
        final url = widget.index < _defaultUrls.length 
            ? _defaultUrls[widget.index] 
            : _defaultUrls[0];
        _controller.loadRequest(Uri.parse(url));
        break;
      case 'share':
        // Implement share functionality
        break;
      case 'copy':
        // Implement copy to clipboard functionality
        break;
    }
  }
}

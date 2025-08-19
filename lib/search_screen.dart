import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'animated_widgets.dart';
import 'responsive.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  List<SearchResult> _searchResults = [];
  bool _isSearching = false;
  String _searchQuery = '';

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutQuart,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutQuart,
    ));

    _animationController.forward();

    // Auto-focus search field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
        _searchQuery = '';
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _searchQuery = query;
    });

    // Simulate search delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Mock search results
    final results = _generateMockResults(query);

    if (mounted) {
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    }
  }

  List<SearchResult> _generateMockResults(String query) {
    final mockResults = [
      SearchResult(
        title: 'مقدمة في البرمجة',
        subtitle: 'دورة شاملة في أساسيات البرمجة',
        icon: Icons.code_rounded,
        type: SearchResultType.course,
        url: 'https://courses.your-website.com/programming-intro',
      ),
      SearchResult(
        title: 'الرياضيات المتقدمة',
        subtitle: 'كتاب في الرياضيات للمستوى المتقدم',
        icon: Icons.functions_rounded,
        type: SearchResultType.book,
        url: 'https://library.your-website.com/advanced-math',
      ),
      SearchResult(
        title: 'امتحان نهاية الفصل',
        subtitle: 'امتحان شامل في المقررات الدراسية',
        icon: Icons.quiz_rounded,
        type: SearchResultType.exam,
        url: 'https://exams.your-website.com/final-exam',
      ),
      SearchResult(
        title: 'تطوير التطبيقات',
        subtitle: 'مشروع تطوير تطبيق جوال',
        icon: Icons.phone_android_rounded,
        type: SearchResultType.project,
        url: 'https://projects.your-website.com/mobile-app',
      ),
    ];

    return mockResults
        .where((result) => 
            result.title.toLowerCase().contains(query.toLowerCase()) ||
            result.subtitle.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: ResponsiveBuilder(
        mobile: _buildMobileSearch(context),
        tablet: _buildTabletSearch(context),
        desktop: _buildDesktopSearch(context),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: const Icon(Icons.arrow_back_rounded),
        tooltip: 'العودة',
      ),
      title: const Text('البحث'),
      elevation: 0,
    );
  }

  Widget _buildMobileSearch(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Column(
          children: [
            _buildSearchBar(context),
            Expanded(child: _buildSearchContent(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildTabletSearch(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 700),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              children: [
                _buildSearchBar(context),
                Expanded(child: _buildSearchContent(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopSearch(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 900),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              children: [
                _buildSearchBar(context),
                Expanded(child: _buildSearchContent(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.responsivePadding),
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
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocus,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          hintText: 'ابحث في المحتوى...',
          hintStyle: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
          prefixIcon: _isSearching
              ? Container(
                  width: 20,
                  height: 20,
                  padding: const EdgeInsets.all(12),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                )
              : const Icon(Icons.search_rounded),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _performSearch('');
                  },
                  icon: const Icon(Icons.clear_rounded),
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
        ),
        onChanged: _performSearch,
        onSubmitted: _performSearch,
      ),
    ).animate()
      .fadeIn(duration: 600.ms)
      .slideY(begin: -0.2, end: 0, duration: 600.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildSearchContent(BuildContext context) {
    if (_searchQuery.isEmpty) {
      return _buildSearchSuggestions(context);
    }

    if (_isSearching) {
      return _buildLoadingState(context);
    }

    if (_searchResults.isEmpty) {
      return _buildEmptyState(context);
    }

    return _buildSearchResults(context);
  }

  Widget _buildSearchSuggestions(BuildContext context) {
    final suggestions = [
      'البرمجة',
      'الرياضيات',
      'الفيزياء',
      'الكيمياء',
      'التاريخ',
      'اللغة العربية',
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.all(context.responsivePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'اقتراحات البحث',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions.map((suggestion) {
              return ActionChip(
                label: Text(suggestion),
                onPressed: () {
                  _searchController.text = suggestion;
                  _performSearch(suggestion);
                },
                backgroundColor: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                side: BorderSide.none,
              );
            }).toList(),
          ),
        ],
      ),
    ).animate()
      .fadeIn(duration: 800.ms, delay: 200.ms)
      .slideY(begin: 0.2, end: 0, duration: 800.ms, curve: Curves.easeOutQuart);
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'جارٍ البحث...',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد نتائج',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'جرب البحث بكلمات أخرى',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    ).animate()
      .fadeIn(duration: 600.ms)
      .scale(begin: const Offset(0.8, 0.8), duration: 600.ms);
  }

  Widget _buildSearchResults(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.all(context.responsivePadding),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final result = _searchResults[index];
        return ModernCard(
          margin: const EdgeInsets.only(bottom: 12),
          onTap: () => _handleResultTap(result),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getResultColor(result.type).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  result.icon,
                  color: _getResultColor(result.type),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      result.subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getResultColor(result.type).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _getResultTypeLabel(result.type),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _getResultColor(result.type),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
              ),
            ],
          ),
        ).animate(delay: Duration(milliseconds: index * 100))
          .fadeIn(duration: 600.ms)
          .slideX(begin: 0.2, end: 0, duration: 600.ms, curve: Curves.easeOutQuart);
      },
    );
  }

  Color _getResultColor(SearchResultType type) {
    switch (type) {
      case SearchResultType.course:
        return Colors.blue;
      case SearchResultType.book:
        return Colors.green;
      case SearchResultType.exam:
        return Colors.orange;
      case SearchResultType.project:
        return Colors.purple;
    }
  }

  String _getResultTypeLabel(SearchResultType type) {
    switch (type) {
      case SearchResultType.course:
        return 'دورة';
      case SearchResultType.book:
        return 'كتاب';
      case SearchResultType.exam:
        return 'امتحان';
      case SearchResultType.project:
        return 'مشروع';
    }
  }

  void _handleResultTap(SearchResult result) {
    // Navigate to WebView with the result URL
    context.push('/webview/0'); // You can modify this to handle specific URLs
  }
}

class SearchResult {
  final String title;
  final String subtitle;
  final IconData icon;
  final SearchResultType type;
  final String url;

  const SearchResult({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.type,
    required this.url,
  });
}

enum SearchResultType {
  course,
  book,
  exam,
  project,
}

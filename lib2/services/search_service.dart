import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math' as math;

class SearchService {
  static final SearchService _instance = SearchService._internal();
  factory SearchService() => _instance;
  SearchService._internal();

  final List<String> _searchHistory = [];
  final List<SearchResult> _recentResults = [];
  final StreamController<List<String>> _suggestionsController = 
      StreamController<List<String>>.broadcast();

  Stream<List<String>> get suggestionsStream => _suggestionsController.stream;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);

  // قاعدة بيانات وهمية للبحث
  final List<SearchableItem> _database = [
    SearchableItem(
      id: '1',
      title: 'دورة البرمجة المتقدمة',
      description: 'تعلم البرمجة المتقدمة مع أحدث التقنيات',
      category: 'دورات',
      tags: ['برمجة', 'تطوير', 'تقنية'],
      type: SearchItemType.course,
    ),
    SearchableItem(
      id: '2',
      title: 'أساسيات التصميم',
      description: 'تعلم أساسيات التصميم الجرافيكي',
      category: 'دورات',
      tags: ['تصميم', 'جرافيك', 'فوتوشوب'],
      type: SearchItemType.course,
    ),
    SearchableItem(
      id: '3',
      title: 'كتاب الذكاء الاصطناعي',
      description: 'دليل شامل للذكاء الاصطناعي وتطبيقاته',
      category: 'كتب',
      tags: ['ذكاء اصطناعي', 'تعلم آلة', 'تقنية'],
      type: SearchItemType.book,
    ),
    SearchableItem(
      id: '4',
      title: 'مشروع تطبيق الجوال',
      description: 'مشروع تطوير تطبيق جوال متكامل',
      category: 'مشاريع',
      tags: ['تطبيق', 'جوال', 'فلاتر'],
      type: SearchItemType.project,
    ),
    SearchableItem(
      id: '5',
      title: 'خدمة الاستشارات التقنية',
      description: 'استشارات تقنية متخصصة للشركات',
      category: 'خدمات',
      tags: ['استشارات', 'تقنية', 'شركات'],
      type: SearchItemType.service,
    ),
  ];

  Future<List<SearchResult>> search(String query, {
    SearchFilter? filter,
    int limit = 20,
  }) async {
    if (query.trim().isEmpty) return [];

    // إضافة إلى تاريخ البحث
    _addToHistory(query);

    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(milliseconds: 300));

    final results = <SearchResult>[];
    final lowerQuery = query.toLowerCase();

    for (final item in _database) {
      double score = 0;

      // البحث في العنوان (أولوية عالية)
      if (item.title.toLowerCase().contains(lowerQuery)) {
        score += 10;
        if (item.title.toLowerCase().startsWith(lowerQuery)) {
          score += 5; // أولوية إضافية للمطابقة في البداية
        }
      }

      // البحث في الوصف
      if (item.description.toLowerCase().contains(lowerQuery)) {
        score += 5;
      }

      // البحث في العلامات
      for (final tag in item.tags) {
        if (tag.toLowerCase().contains(lowerQuery)) {
          score += 3;
        }
      }

      // البحث في الفئة
      if (item.category.toLowerCase().contains(lowerQuery)) {
        score += 2;
      }

      // تطبيق الفلتر
      if (filter != null && !_matchesFilter(item, filter)) {
        score = 0;
      }

      if (score > 0) {
        results.add(SearchResult(
          item: item,
          score: score,
          highlightedTitle: _highlightText(item.title, query),
          highlightedDescription: _highlightText(item.description, query),
        ));
      }
    }

    // ترتيب النتائج حسب النقاط
    results.sort((a, b) => b.score.compareTo(a.score));

    // تحديد عدد النتائج
    final limitedResults = results.take(limit).toList();

    // حفظ النتائج الحديثة
    _recentResults.clear();
    _recentResults.addAll(limitedResults);

    return limitedResults;
  }

  List<String> getSuggestions(String query) {
    if (query.trim().isEmpty) return _getPopularSuggestions();

    final suggestions = <String>[];
    final lowerQuery = query.toLowerCase();

    // اقتراحات من تاريخ البحث
    for (final historyItem in _searchHistory.reversed) {
      if (historyItem.toLowerCase().contains(lowerQuery) && 
          !suggestions.contains(historyItem)) {
        suggestions.add(historyItem);
      }
    }

    // اقتراحات من قاعدة البيانات
    for (final item in _database) {
      // من العناوين
      if (item.title.toLowerCase().contains(lowerQuery) && 
          !suggestions.contains(item.title)) {
        suggestions.add(item.title);
      }

      // من العلامات
      for (final tag in item.tags) {
        if (tag.toLowerCase().contains(lowerQuery) && 
            !suggestions.contains(tag)) {
          suggestions.add(tag);
        }
      }
    }

    return suggestions.take(8).toList();
  }

  List<String> _getPopularSuggestions() {
    return [
      'دورات البرمجة',
      'تصميم جرافيك',
      'ذكاء اصطناعي',
      'تطوير تطبيقات',
      'استشارات تقنية',
      'مشاريع تخرج',
    ];
  }

  void _addToHistory(String query) {
    _searchHistory.remove(query); // إزالة إذا كان موجود
    _searchHistory.insert(0, query); // إضافة في المقدمة
    
    // الاحتفاظ بآخر 20 عملية بحث
    if (_searchHistory.length > 20) {
      _searchHistory.removeRange(20, _searchHistory.length);
    }
  }

  bool _matchesFilter(SearchableItem item, SearchFilter filter) {
    if (filter.types.isNotEmpty && !filter.types.contains(item.type)) {
      return false;
    }
    
    if (filter.categories.isNotEmpty && !filter.categories.contains(item.category)) {
      return false;
    }

    return true;
  }

  String _highlightText(String text, String query) {
    if (query.trim().isEmpty) return text;
    
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    
    if (!lowerText.contains(lowerQuery)) return text;
    
    final index = lowerText.indexOf(lowerQuery);
    if (index == -1) return text;
    
    return text.substring(0, index) + 
           '**${text.substring(index, index + query.length)}**' +
           text.substring(index + query.length);
  }

  void clearHistory() {
    _searchHistory.clear();
  }

  void removeFromHistory(String query) {
    _searchHistory.remove(query);
  }
}

enum SearchItemType {
  course,
  book,
  project,
  service,
  article,
}

class SearchableItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final List<String> tags;
  final SearchItemType type;
  final String? imageUrl;
  final DateTime? createdAt;

  const SearchableItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.tags,
    required this.type,
    this.imageUrl,
    this.createdAt,
  });
}

class SearchResult {
  final SearchableItem item;
  final double score;
  final String highlightedTitle;
  final String highlightedDescription;

  const SearchResult({
    required this.item,
    required this.score,
    required this.highlightedTitle,
    required this.highlightedDescription,
  });
}

class SearchFilter {
  final List<SearchItemType> types;
  final List<String> categories;
  final DateRange? dateRange;

  const SearchFilter({
    this.types = const [],
    this.categories = const [],
    this.dateRange,
  });
}

class DateRange {
  final DateTime start;
  final DateTime end;

  const DateRange({required this.start, required this.end});
}

class AdvancedSearchDialog extends StatefulWidget {
  final String initialQuery;
  final Function(String)? onSearch;

  const AdvancedSearchDialog({
    super.key,
    this.initialQuery = '',
    this.onSearch,
  });

  @override
  State<AdvancedSearchDialog> createState() => _AdvancedSearchDialogState();
}

class _AdvancedSearchDialogState extends State<AdvancedSearchDialog>
    with TickerProviderStateMixin {
  late TextEditingController _searchController;
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  List<SearchResult> _results = [];
  List<String> _suggestions = [];
  bool _isLoading = false;
  bool _showSuggestions = true;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    
    _searchController = TextEditingController(text: widget.initialQuery);
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_fadeController);
    
    _slideController.forward();
    _fadeController.forward();
    
    _searchController.addListener(_onSearchChanged);
    _loadSuggestions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _slideController.dispose();
    _fadeController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (_searchController.text.trim().isEmpty) {
        _loadSuggestions();
      } else {
        _performSearch();
      }
    });
  }

  void _loadSuggestions() {
    setState(() {
      _suggestions = SearchService().getSuggestions(_searchController.text);
      _showSuggestions = true;
      _results = [];
    });
  }

  void _performSearch() async {
    if (_searchController.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _showSuggestions = false;
    });

    try {
      final results = await SearchService().search(_searchController.text);
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          height: MediaQuery.of(context).size.height * 0.9,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              _buildHeader(),
              _buildSearchBar(),
              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Icon(
              Icons.search_rounded,
              color: Colors.white,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'البحث المتقدم',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'ابحث عن الدورات، الكتب، المشاريع...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          _loadSuggestions();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onSubmitted: (value) {
                _performSearch();
                widget.onSearch?.call(value);
              },
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.mic_rounded),
            onPressed: _startVoiceSearch,
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: Theme.of(context).colorScheme.primary,
            ),
            tooltip: 'البحث الصوتي',
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_showSuggestions) {
      return _buildSuggestions();
    }

    if (_results.isEmpty && _searchController.text.isNotEmpty) {
      return _buildEmptyState();
    }

    return _buildResults();
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'جاري البحث...',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (SearchService().searchHistory.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.history_rounded,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  'عمليات البحث الأخيرة',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    SearchService().clearHistory();
                    _loadSuggestions();
                  },
                  child: const Text('مسح الكل'),
                ),
              ],
            ),
          ),
          ...SearchService().searchHistory.take(5).map((query) =>
            ListTile(
              leading: const Icon(Icons.history_rounded),
              title: Text(query),
              trailing: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  SearchService().removeFromHistory(query);
                  _loadSuggestions();
                },
              ),
              onTap: () {
                _searchController.text = query;
                _performSearch();
              },
            ),
          ),
          const Divider(),
        ],
        
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                'اقتراحات البحث',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        
        Expanded(
          child: ListView.builder(
            itemCount: _suggestions.length,
            itemBuilder: (context, index) {
              final suggestion = _suggestions[index];
              return ListTile(
                leading: const Icon(Icons.search_rounded),
                title: Text(suggestion),
                onTap: () {
                  _searchController.text = suggestion;
                  _performSearch();
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'لم يتم العثور على نتائج',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'جرب استخدام كلمات مختلفة أو أقل تحديداً',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        return _buildResultItem(_results[index], index);
      },
    );
  }

  Widget _buildResultItem(SearchResult result, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 200 + (index * 50)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, (1 - value) * 50),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getTypeColor(result.item.type).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getTypeIcon(result.item.type),
                    color: _getTypeColor(result.item.type),
                  ),
                ),
                title: Text(
                  result.item.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(result.item.description),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: result.item.tags.take(3).map((tag) =>
                        Chip(
                          label: Text(
                            tag,
                            style: const TextStyle(fontSize: 12),
                          ),
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ).toList(),
                    ),
                  ],
                ),
                onTap: () {
                  // التنقل إلى تفاصيل العنصر
                  Navigator.pop(context);
                  widget.onSearch?.call(_searchController.text);
                },
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _getTypeIcon(SearchItemType type) {
    switch (type) {
      case SearchItemType.course:
        return Icons.school_rounded;
      case SearchItemType.book:
        return Icons.book_rounded;
      case SearchItemType.project:
        return Icons.work_rounded;
      case SearchItemType.service:
        return Icons.miscellaneous_services_rounded;
      case SearchItemType.article:
        return Icons.article_rounded;
    }
  }

  Color _getTypeColor(SearchItemType type) {
    switch (type) {
      case SearchItemType.course:
        return Colors.blue;
      case SearchItemType.book:
        return Colors.green;
      case SearchItemType.project:
        return Colors.orange;
      case SearchItemType.service:
        return Colors.purple;
      case SearchItemType.article:
        return Colors.red;
    }
  }

  void _startVoiceSearch() {
    // محاكاة البحث الصوتي
    HapticFeedback.mediumImpact();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('البحث الصوتي'),
        content: const Text('ميزة البحث الصوتي ستكون متاحة قريباً'),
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


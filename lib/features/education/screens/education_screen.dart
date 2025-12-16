import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../providers/education_provider.dart';
import 'article_list_screen.dart';
import 'article_detail_screen.dart';
import '../../../shared/widgets/loading_overlay.dart';

class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final educationProvider = Provider.of<EducationProvider>(context, listen: false);
      educationProvider.fetchCategories();
      educationProvider.fetchArticles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final educationProvider = Provider.of<EducationProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(''),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: LoadingOverlay(
        isLoading: educationProvider.isLoading,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.all(20),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Telusuri Materi',
                    hintStyle: const TextStyle(color: AppColors.primary),
                    prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                        });
                        educationProvider.fetchArticles();
                      },
                    )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(color: AppColors.primary, width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(color: AppColors.primary, width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: const BorderSide(color: AppColors.primary, width: 2),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {});
                  },
                  onSubmitted: (value) {
                    if (value.isNotEmpty) {
                      educationProvider.searchArticles(value);
                    }
                  },
                ),
              ),

              // Categories Grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: educationProvider.categories.isEmpty
                    ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Tidak ada kategori',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
                    : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 20,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: educationProvider.categories.length,
                  itemBuilder: (context, index) {
                    final category = educationProvider.categories[index];
                    return _buildCategoryCard(context, category, educationProvider);
                  },
                ),
              ),

              const SizedBox(height: 30),

              // Articles Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Artikel Terbaru',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ArticleListScreen(),
                          ),
                        );
                      },
                      child: const Text('Lihat Semua'),
                    ),
                  ],
                ),
              ),

              // Articles List
              educationProvider.articles.isEmpty
                  ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Tidak ada artikel',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              )
                  : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: educationProvider.articles.take(5).length,
                itemBuilder: (context, index) {
                  final article = educationProvider.articles[index];
                  return _buildArticleCard(context, article);
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String categoryName) {
    // Konversi nama kategori ke lowercase untuk matching
    final name = categoryName.toLowerCase();

    // Map icon berdasarkan kata kunci dalam nama kategori
    if (name.contains('stunt') || name.contains('definisi')) {
      return Icons.accessibility_new;
    } else if (name.contains('penyebab')) {
      return Icons.error_outline;
    } else if (name.contains('dampak')) {
      return Icons.warning_amber_rounded;
    } else if (name.contains('gizi') || name.contains('nutrisi')) {
      return Icons.restaurant;
    } else if (name.contains('hamil') || name.contains('ibu') || name.contains('kek')) {
      return Icons.pregnant_woman;
    } else if (name.contains('kesehatan') || name.contains('reproduksi')) {
      return Icons.favorite;
    } else if (name.contains('nikah') || name.contains('menikah')) {
      return Icons.favorite_border;
    } else if (name.contains('asi') || name.contains('susu')) {
      return Icons.child_care;
    } else if (name.contains('hpk') || name.contains('1000')) {
      return Icons.child_friendly;
    } else if (name.contains('fisik') || name.contains('aktivitas') || name.contains('olahraga')) {
      return Icons.directions_run;
    } else if (name.contains('orang tua') || name.contains('parenting')) {
      return Icons.family_restroom;
    } else if (name.contains('cegah') || name.contains('pencegahan')) {
      return Icons.shield;
    } else {
      return Icons.article;
    }
  }

  Widget _buildCategoryCard(BuildContext context, category, EducationProvider provider) {
    return InkWell(
      onTap: () {
        provider.fetchArticles(categoryId: category.id);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary,
                width: 5,
              ),
              color: Colors.white,
            ),
            child: Center(
              child: Icon(
                _getCategoryIcon(category.name ?? ''),
                size: 40,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            category.name ?? '',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildArticleCard(BuildContext context, article) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ArticleDetailScreen(article: article),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.article,
                  size: 40,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title ?? 'Artikel',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (article.author != null && article.author!.isNotEmpty) ...[
                          const Icon(Icons.person, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              article.author!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        if (article.readTime != null) ...[
                          const Icon(Icons.access_time, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            '${article.readTime} min',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
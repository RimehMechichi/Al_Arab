import '../models/article_model.dart';

class SampleArticles {
  static final List<ArticleModel> articles = [
    ArticleModel(
      id: '1',
      title: 'الاقتصاد العالمي يشهد تعافياً قوياً',
      subtitle: 'تحقيق نمو اقتصادي بنسبة 5% في الربع الأخير',
      description:
          'أظهرت البيانات الاقتصادية الجديدة تحسناً ملحوظاً في أداء الاقتصاد العالمي مع توقعات بمستقبل مزدهر.',
      imageUrl: 'https://via.placeholder.com/400x300?text=Economy',
      category: 'اقتصاد',
      author: 'أحمد محمد',
      publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
      viewCount: 1250,
    ),
    ArticleModel(
      id: '2',
      title: 'فريق الكرة يحتل المركز الأول',
      subtitle: 'انتصار حاسم على الفريق المنافس في المباراة القاسية',
      description:
          'حقق فريق الكرة فوزاً تاريخياً بنتيجة 3-1 على الفريق المنافس في مباراة مثيرة.',
      imageUrl: 'https://via.placeholder.com/400x300?text=Sports',
      category: 'رياضة',
      author: 'فاطمة علي',
      publishedAt: DateTime.now().subtract(const Duration(hours: 5)),
      viewCount: 2100,
    ),
    ArticleModel(
      id: '3',
      title: 'تقدم تكنولوجي جديد في الذكاء الاصطناعي',
      subtitle: 'شركة عملاقة تعلن عن نموذج ذكاء اصطناعي ثوري',
      description:
          'أعلنت إحدى الشركات الرائدة عن نموذج ذكاء اصطناعي جديد يتفوق على جميع النماذج السابقة.',
      imageUrl: 'https://via.placeholder.com/400x300?text=Technology',
      category: 'تكنولوجيا',
      author: 'محمود حسن',
      publishedAt: DateTime.now().subtract(const Duration(hours: 8)),
      viewCount: 3400,
    ),
    ArticleModel(
      id: '4',
      title: 'اكتشاف علمي جديد في الفضاء',
      subtitle: 'فلكيون يكتشفون نجماً غريباً غير معروف',
      description:
          'اكتشف فريق من الفلكيين نجماً جديداً يتمتع بخصائص فريدة لم تُشاهد من قبل.',
      imageUrl: 'https://via.placeholder.com/400x300?text=Science',
      category: 'علوم',
      author: 'سارة إبراهيم',
      publishedAt: DateTime.now().subtract(const Duration(days: 1)),
      viewCount: 1880,
    ),
    ArticleModel(
      id: '5',
      title: 'معرض فني عالمي يقام في العاصمة',
      subtitle: 'أعمال فنية من أشهر الفنانين حول العالم',
      description:
          'ينظم المتحف الوطني معرضاً فنياً عالمياً يضم أعمالاً نادرة من أشهر الفنانين العالميين.',
      imageUrl: 'https://via.placeholder.com/400x300?text=Art',
      category: 'فن',
      author: 'ليلى محمود',
      publishedAt: DateTime.now().subtract(const Duration(days: 2)),
      viewCount: 950,
    ),
    ArticleModel(
      id: '6',
      title: 'سياسة جديدة لتحسين الخدمات الحكومية',
      subtitle: 'الحكومة تطرح خطة شاملة لتطوير الخدمات العامة',
      description:
          'أعلنت الحكومة عن سياسة جديدة تهدف إلى تحسين جودة الخدمات الحكومية وتسريع الإجراءات.',
      imageUrl: 'https://via.placeholder.com/400x300?text=Politics',
      category: 'سياسة',
      author: 'عمر الحسن',
      publishedAt: DateTime.now().subtract(const Duration(days: 3)),
      viewCount: 2450,
    ),
  ];

  static List<ArticleModel> getArticlesByCategory(String category) {
    return articles.where((article) => article.category == category).toList();
  }

  static List<ArticleModel> getPaginatedArticles(int page, int pageSize) {
    final startIndex = (page - 1) * pageSize;
    final endIndex = startIndex + pageSize;
    if (startIndex >= articles.length) {
      return [];
    }
    return articles.sublist(
      startIndex,
      endIndex > articles.length ? articles.length : endIndex,
    );
  }
}

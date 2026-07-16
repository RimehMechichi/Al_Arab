import '../models/article_model.dart';

class FeedSeed {
  const FeedSeed._();

  static List<ArticleModel> articles(DateTime now) => [
    ArticleModel(
      id: 'featured-economy',
      title: 'قمة اقتصادية إقليمية تنطلق في تونس',
      subtitle: 'قادة وخبراء يناقشون فرص الاستثمار والنمو المستدام',
      description:
          'انطلقت في تونس أعمال القمة الاقتصادية بمشاركة خبراء وممثلين عن مؤسسات إقليمية ودولية.',
      imageUrl: '',
      category: 'اقتصاد',
      author: 'فريق التحرير',
      publishedAt: now.subtract(const Duration(minutes: 38)),
      viewCount: 2840,
    ),
    ArticleModel(
      id: 'local-investment',
      title: 'إصلاح جديد لمجلة الاستثمار يدخل حيز التنفيذ',
      subtitle: 'حزمة إجراءات لتسهيل بعث المشاريع ودعم المستثمرين',
      description:
          'تدخل الإجراءات الجديدة حيز التنفيذ بهدف تبسيط المسارات الإدارية وتحفيز الاستثمار.',
      imageUrl: '',
      category: 'تونس',
      author: 'فريق التحرير',
      publishedAt: now.subtract(const Duration(hours: 2)),
      viewCount: 1760,
    ),
    ArticleModel(
      id: 'sports-team',
      title: 'المنتخب الوطني يتأهل إلى النهائي',
      subtitle: 'أداء قوي وحضور جماهيري لافت في نصف النهائي',
      description:
          'حسم المنتخب الوطني بطاقة التأهل بعد مباراة قوية شهدت أداء جماعيا مميزا.',
      imageUrl: '',
      category: 'رياضة',
      author: 'فريق التحرير',
      publishedAt: now.subtract(const Duration(hours: 4)),
      viewCount: 5210,
    ),
    ArticleModel(
      id: 'weekly-weather',
      title: 'الحرارة تستقر أمام البرود هذا الأسبوع',
      subtitle: 'توقعات بأجواء معتدلة وانخفاض طفيف ليلا',
      description:
          'تشير التوقعات إلى استقرار درجات الحرارة مع هبوب رياح معتدلة في عدد من المناطق.',
      imageUrl: '',
      category: 'اقتصاد',
      author: 'فريق التحرير',
      publishedAt: now.subtract(const Duration(hours: 6)),
      viewCount: 1320,
    ),
    ArticleModel(
      id: 'world-dialogue',
      title: 'اجتماع دولي يدعو إلى تعزيز الحوار',
      subtitle: 'مبادرة جديدة لدعم التعاون بين دول المنطقة',
      description:
          'اتفق المشاركون على إطلاق مسار تعاون جديد يركز على التنمية والاستقرار.',
      imageUrl: '',
      category: 'العالم',
      author: 'وكالات',
      publishedAt: now.subtract(const Duration(hours: 9)),
      viewCount: 980,
    ),
    ArticleModel(
      id: 'culture-festival',
      title: 'تونس تحتفي بالفنون في مهرجان ثقافي جديد',
      subtitle: 'برنامج يجمع الموسيقى والمسرح والفنون البصرية',
      description:
          'يستضيف المهرجان فنانين من تونس والعالم ضمن برنامج يمتد على عدة أيام.',
      imageUrl: '',
      category: 'تونس',
      author: 'قسم الثقافة',
      publishedAt: now.subtract(const Duration(days: 1)),
      viewCount: 740,
    ),
  ];
}

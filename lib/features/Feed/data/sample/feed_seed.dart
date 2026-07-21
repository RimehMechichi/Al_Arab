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
      category: 'سياسة',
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
      category: 'منوعات',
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
      category: 'ثقافة وفنون',
      author: 'قسم الثقافة',
      publishedAt: now.subtract(const Duration(days: 1)),
      viewCount: 740,
    ),
    ArticleModel(
      id: 'opinion-future',
      title: 'رأي: كيف نصنع مستقبلاً عربياً أكثر ازدهاراً؟',
      subtitle: 'قراءة في فرص التعاون والمعرفة والابتكار في المنطقة',
      description:
          'يستعرض الكاتب أبرز الفرص التي يمكن البناء عليها لتعزيز التنمية والتعاون في المنطقة العربية.',
      imageUrl: '',
      category: 'رأي',
      author: 'قسم الرأي',
      tags: const ['مجتمع'],
      publishedAt: now.subtract(const Duration(days: 1, hours: 4)),
      viewCount: 1160,
    ),
    ArticleModel(
      id: 'opinion-baghdad-visit',
      title: 'زيارة إيرانية إلى بغداد.. مبادرة واعدة تستوجب التفاعل الإيجابي',
      subtitle: 'قراءة في التحولات السياسية والعلاقات الإقليمية',
      description:
          'يناقش الكاتب دلالات الزيارة الأخيرة وفرص تحويلها إلى مساحة للحوار والتعاون الإقليمي.',
      imageUrl: '',
      category: 'رأي',
      author: 'خيرالله خيرالله',
      tags: const ['سياسة'],
      publishedAt: now.subtract(const Duration(hours: 5)),
      viewCount: 1940,
    ),
    ArticleModel(
      id: 'opinion-dubai-israel',
      title: 'زيارة إدريس دبي إلى إسرائيل.. خلفيات ومفارقات',
      subtitle: 'مقاربة لتوازنات المصالح والتحالفات الجديدة',
      description:
          'يتوقف المقال عند خلفيات الزيارة وما تعكسه من تغيرات في شبكة العلاقات والمصالح.',
      imageUrl: '',
      category: 'رأي',
      author: 'عبدالباسط سيدا',
      tags: const ['سياسة'],
      publishedAt: now.subtract(const Duration(hours: 8)),
      viewCount: 1620,
    ),
    ArticleModel(
      id: 'opinion-iranian-unity',
      title: 'الورطة الإيرانية في مؤتمر الوحدة الإسلامية',
      subtitle: 'أسئلة حول الخطاب السياسي وحدود تأثيره',
      description:
          'تحليل لمضامين الخطاب المصاحب للمؤتمر ومدى اتساقه مع التحديات التي تواجه المنطقة.',
      imageUrl: '',
      category: 'رأي',
      author: 'عدلي صادق',
      tags: const ['سياسة'],
      publishedAt: now.subtract(const Duration(days: 1)),
      viewCount: 1380,
    ),
    ArticleModel(
      id: 'opinion-personal-blog',
      title: 'أخيراً.. مدونة الأحوال الشخصية',
      subtitle: 'المجتمع والتحولات القانونية في مرآة النقاش العام',
      description:
          'مقال يناقش أثر التشريعات الجديدة على الأسرة والمجتمع ومساحة الحوار المطلوبة حولها.',
      imageUrl: '',
      category: 'رأي',
      author: 'حامد الكيلاني',
      tags: const ['مجتمع'],
      publishedAt: now.subtract(const Duration(days: 2)),
      viewCount: 970,
    ),
    ArticleModel(
      id: 'opinion-arab-economy',
      title: 'الاقتصاد العربي بين فرص التكامل وتحديات التمويل',
      subtitle: 'رؤية في سبل تحويل الإمكانات المشتركة إلى نمو مستدام',
      description:
          'يستعرض المقال فرص التكامل الاقتصادي العربي والعقبات التي تعطل الاستثمار المشترك.',
      imageUrl: '',
      category: 'رأي',
      author: 'محمد كمال',
      tags: const ['اقتصاد'],
      publishedAt: now.subtract(const Duration(days: 2, hours: 6)),
      viewCount: 1250,
    ),
    ArticleModel(
      id: 'daily-video',
      title: 'بالفيديو: أبرز أحداث اليوم في دقيقتين',
      subtitle: 'موجز مرئي سريع لأهم الأخبار العربية والدولية',
      description:
          'شاهد ملخصاً لأبرز الأخبار والتطورات التي تصدرت المشهد خلال الساعات الماضية.',
      imageUrl: '',
      category: 'فيديو',
      author: 'فريق الفيديو',
      publishedAt: now.subtract(const Duration(hours: 3)),
      viewCount: 3260,
    ),
    ArticleModel(
      id: 'print-edition',
      title: 'العدد الجديد من صحيفة العرب متاح الآن',
      subtitle: 'ملفات وتحليلات معمقة في السياسة والاقتصاد والثقافة',
      description:
          'تصفح أبرز موضوعات العدد الورقي الجديد وتقارير مراسلي العرب من مختلف العواصم.',
      imageUrl: '',
      category: 'العدد الورقي',
      author: 'هيئة التحرير',
      publishedAt: now.subtract(const Duration(days: 1)),
      viewCount: 820,
    ),
  ];
}

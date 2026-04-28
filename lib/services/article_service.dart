import '../models/article.dart';
import 'supabase_service.dart';

class ArticleService {
  const ArticleService();

  static const placeholderImageUrl = '';

  Future<List<Article>> listArticlesRemoteFirst() async {
    final supabase = const SupabaseService();
    if (!supabase.isConfigured) return listArticles();
    final articles = await supabase.listArticles();
    return articles.isEmpty ? listArticles() : articles;
  }

  Future<Article> findByIdRemoteFirst(String id) async {
    final supabase = const SupabaseService();
    if (!supabase.isConfigured) return findById(id);
    try {
      return await supabase.getArticle(id);
    } catch (_) {
      return findById(id);
    }
  }

  List<Article> listArticles() => const [
        Article(
          id: 'small-breathing-resets',
          title: 'Small breathing resets for busy days',
          description:
              'Three simple ways to calm your body when the day starts to feel too loud.',
          subtitle:
              'Small pauses can help your nervous system find a steadier rhythm.',
          readingTime: '4 min read',
          body: [
            'Busy days can make your body feel as if it has to keep running long after your mind is asking for rest. A breathing reset is not a cure for everything, but it can create a small pocket of safety.',
            'Start with one full breath before your next scroll, reply, or task. Inhale slowly through your nose, soften your shoulders, and exhale as if you are releasing pressure from your chest.',
            'Try the 4-4-6 rhythm: breathe in for four counts, hold gently for four, and breathe out for six. The longer exhale tells your body that it does not have to stay on high alert.',
            'You can also pair breath with a phrase: “I am here now.” Repeat it quietly while you breathe. Let it be simple. Let it be enough for this moment.',
          ],
          source: 'PSYCHAM Wellness',
          url: 'https://psychamx.vercel.app',
          imageUrl:
              'https://images.unsplash.com/photo-1506126613408-eca07ce68773?auto=format&fit=crop&w=1200&q=80',
          category: 'Self-care',
          isPdf: false,
        ),
        Article(
          id: 'africa-cdc-human-right',
          title: 'Mental Health, A Universal Human Right for Africans',
          description:
              'Africa CDC reflects on mental health as part of wellbeing, community life, and human rights across African contexts.',
          source: 'Africa CDC',
          url:
              'https://africacdc.org/news-item/mental-health-a-universal-human-right-for-africans/',
          imageUrl:
              'https://africacdc.org/wp-content/uploads/2023/10/WORLD-MENTAL-HEALTH-DAY.jpg',
          category: 'Rights & Awareness',
          isPdf: false,
        ),
        Article(
          id: 'iss-language-care',
          title: 'Rethinking the Language of Mental Healthcare in Africa',
          description:
              'A look at how stigma and wording shape mental healthcare access, trust, and support-seeking across African communities.',
          source: 'ISS Africa',
          url:
              'https://issafrica.org/iss-today/rethinking-the-language-of-mental-healthcare-in-africa',
          imageUrl:
              'https://issafrica.s3.amazonaws.com/site/images/banners/2023-10-30-iss-today-metal-health-uganda-banner.jpg',
          category: 'Language & Stigma',
          isPdf: false,
        ),
        Article(
          id: 'african-arguments-new-approach',
          title: 'Mental Health in Africa: The Need for a New Approach',
          description:
              'Explores why mental healthcare needs more accessible, affordable, community-aware approaches, including African-led innovations.',
          source: 'African Arguments',
          url:
              'https://africanarguments.org/2019/12/mental-health-in-africa-the-need-for-a-new-approach/',
          imageUrl:
              'https://africanarguments.org/wp-content/uploads/2019/12/mental-health-africa-e1575291217390.jpg',
          category: 'Care Innovation',
          isPdf: false,
        ),
        Article(
          id: 'womenlift-conversation',
          title: 'A Conversation on Mental Health in Africa',
          description:
              'A reflective interview on mental health awareness, young people, stigma, and the work of expanding care in African settings.',
          source: 'WomenLift Health',
          url:
              'https://www.womenlifthealth.org/article/mental-health-awareness-month-a-conversation-on-mental-health-in-africa-with-hildegarde-mukasakindi/',
          imageUrl:
              'https://www.womenlifthealth.org/wp-content/uploads/2025/05/Hildegarde-Mukasakindi.jpeg',
          category: 'Conversation',
          isPdf: false,
        ),
        Article(
          id: 'cambridge-bridging-gaps',
          title: 'Revolutionising Mental Health in Africa',
          description:
              'A journal article preview on bridging gaps, breaking down barriers, and improving systems for mental health care in Africa.',
          source: 'Cambridge Core',
          url:
              'https://www.cambridge.org/core/journals/bjpsych-international/article/revolutionising-mental-health-in-africa-bridging-gaps-and-breaking-down-barriers/EA578C8314A6EB162571C2810D25BCEE',
          imageUrl:
              'https://static.cambridge.org/covers/BJI_0_0_0/bjpsych_international.jpg?send-full-size-image=true',
          category: 'Research',
          isPdf: false,
        ),
        Article(
          id: 'mha-cultural-beliefs',
          title:
              'African Mental Health: Historical Context and Cultural Beliefs',
          description:
              'An educational overview of cultural beliefs, historical context, and how these factors affect mental health understanding.',
          source: 'Mental Health America',
          url:
              'https://mhanational.org/resources/african-mental-health-historical-context-and-cultural-beliefs/',
          imageUrl:
              'https://mhanational.org/wp-content/uploads/2025/02/kids-and-teens-time-to-talk.jpg',
          category: 'Culture',
          isPdf: false,
        ),
        Article(
          id: 'ras-report',
          title: 'Mental Health in Africa Report',
          description:
              'A report preview focused on mental health challenges, social context, and care considerations across African countries.',
          source: 'Royal African Society',
          url:
              'https://royalafricansociety.org/wp-content/uploads/2020/02/RAS_Mental-Health-in-Africa-Report.pdf',
          imageUrl: placeholderImageUrl,
          category: 'PDF Report',
          isPdf: true,
        ),
        Article(
          id: 'scibase-public-health',
          title: 'Mental Health, Epidemiology, and Public Health in Africa',
          description:
              'A public-health article preview connected to mental health, population wellbeing, and health-system awareness.',
          source: 'SciBase Journals',
          url:
              'https://scibasejournals.org/epidemiology-and-public-health/1007.html',
          imageUrl: placeholderImageUrl,
          category: 'Public Health',
          isPdf: false,
        ),
        Article(
          id: 'ican-survive-youth-toolkit',
          title: 'I Can Survive: Mental Health Youth Advocacy Toolkit',
          description:
              'A youth advocacy toolkit preview with education and support materials for mental health awareness and community action.',
          source: 'MHPSS Hub',
          url:
              'https://mhpsshub.org/wp-content/uploads/2024/02/ICanSurvive-Mental-Health-Youth-Advocacy-Toolkit.pdf',
          imageUrl: placeholderImageUrl,
          category: 'Youth Toolkit',
          isPdf: true,
        ),
        Article(
          id: 'hsd-fmsb-mental-health',
          title: 'Mental Health Care Article from Health Sciences and Disease',
          description:
              'A downloadable academic article preview related to mental health care, awareness, and African health contexts.',
          source: 'Health Sciences and Disease',
          url:
              'https://www.hsd-fmsb.org/index.php/hsd/article/download/5099/3933/15363',
          imageUrl: placeholderImageUrl,
          category: 'Academic PDF',
          isPdf: true,
        ),
      ];

  Article findById(String id) {
    return listArticles().firstWhere((article) => article.id == id);
  }
}

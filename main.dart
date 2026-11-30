import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

void main() => runApp(const MotqenApp());

const navy = Color(0xFF12344A);
const teal = Color(0xFF159B83);

class MotqenApp extends StatelessWidget {
  const MotqenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'متقن',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: navy),
        scaffoldBackgroundColor: const Color(0xFFF6F8FA),
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  String level = 'A1 – مبتدئ';
  int learnedWords = 0;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      level = p.getString('level') ?? 'A1 – مبتدئ';
      learnedWords = p.getInt('words') ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(level: level, words: learnedWords,
        onStart: () => setState(() => index = 2)),
      LessonsPage(),
      ConversationPage(onWordLearned: () async {
        final p = await SharedPreferences.getInstance();
        final next = (p.getInt('words') ?? 0) + 1;
        await p.setInt('words', next);
        setState(() => learnedWords = next);
      }),
      ProgressPage(level: level, words: learnedWords),
      const SettingsPage(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: pages[index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (v) => setState(() => index = v),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'الدروس'),
            NavigationDestination(icon: Icon(Icons.mic_none), label: 'المحادثة'),
            NavigationDestination(icon: Icon(Icons.insights_outlined), label: 'تقدمي'),
            NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'الإعدادات'),
          ],
        ),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final String level;
  final int words;
  final VoidCallback onStart;
  const DashboardPage({super.key, required this.level, required this.words, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(slivers: [
      SliverAppBar(
        expandedHeight: 190, pinned: true,
        backgroundColor: navy,
        flexibleSpace: FlexibleSpaceBar(
          title: const Text('مُتقن', style: TextStyle(fontWeight: FontWeight.bold)),
          background: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [navy, Color(0xFF1D6071)], begin: Alignment.topRight, end: Alignment.bottomLeft)),
            child: const Padding(
              padding: EdgeInsets.fromLTRB(22, 92, 22, 18),
              child: Align(
                alignment: Alignment.bottomRight,
                child: Text('أهلاً بك! مستعد لإتقان الإنجليزية؟',
                  style: TextStyle(color: Colors.white, fontSize: 17)),
              ),
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.all(18),
        sliver: SliverList.list(children: [
          Card(
            elevation: 0, color: navy,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('مستواك الحالي', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 8),
                Text(level, style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                ClipRRect(borderRadius: BorderRadius.circular(20),
                  child: const LinearProgressIndicator(value: 0.08, minHeight: 8,
                    backgroundColor: Colors.white24, color: Color(0xFF62D6B5))),
                const SizedBox(height: 8),
                const Text('كل محادثة تقرّبك من الطلاقة', style: TextStyle(color: Colors.white70)),
              ]),
            ),
          ),
          const SizedBox(height: 18),
          const Text('ماذا تريد أن تفعل اليوم؟', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.25,
            children: [
              _ActionTile(icon: Icons.mic, title: 'محادثة مباشرة', subtitle: 'تحدث مع مدرسك', color: teal, onTap: onStart),
              _ActionTile(icon: Icons.menu_book, title: 'الدروس', subtitle: 'تعلم خطوة بخطوة', onTap: () {}),
              _ActionTile(icon: Icons.quiz_outlined, title: 'اختبر نفسك', subtitle: 'قيّم مستواك', onTap: () {}),
              _ActionTile(icon: Icons.trending_up, title: 'تقدمي', subtitle: '$words كلمة محفوظة', onTap: () {}),
            ],
          ),
          const SizedBox(height: 18),
          Card(elevation: 0, child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFE0F3EF), child: Icon(Icons.play_circle, color: teal)),
            title: const Text('آخر درس'),
            subtitle: const Text('Introduction – التعارف باللغة الإنجليزية'),
            trailing: const Icon(Icons.chevron_left),
          )),
          const SizedBox(height: 10),
          const Text('ملاحظة: هذه نسخة تأسيسية؛ ربط المدرس الذكي وحفظ سجل المحادثات على السحابة يأتي في مرحلة الربط الخلفي.',
            style: TextStyle(color: Colors.black54, fontSize: 12)),
        ]),
      ),
    ]);
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon; final String title; final String subtitle; final Color color; final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.title, required this.subtitle, this.color = navy, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(18), onTap: onTap,
    child: Ink(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7ECEF))),
      child: Padding(padding: const EdgeInsets.all(14), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 29), const SizedBox(height: 9),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
        ],
      )),
    ),
  );
}

class LessonsPage extends StatelessWidget {
  LessonsPage({super.key});
  final lessons = const [
    ('A0', 'الحروف والأصوات', 'التعرف على الحروف ونطقها'),
    ('A1', 'التعارف والتحية', 'الاسم، البلد، والعمل'),
    ('A1', 'تكوين الجملة', 'ضمائر وأفعال وجمل بسيطة'),
    ('A2', 'الحياة اليومية', 'الروتين والتسوق والمواعيد'),
    ('B1', 'العمل والسفر', 'مواقف عملية ومحادثات أطول'),
    ('B2+', 'الطلاقة والاحتراف', 'النقاش والعروض والتفاوض'),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الدروس')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('مسار تعلمك', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      ...lessons.map((l) => Card(elevation: 0, child: ListTile(
        leading: CircleAvatar(backgroundColor: const Color(0xFFE5F2EF), child: Text(l.$1, style: const TextStyle(color: teal, fontWeight: FontWeight.bold))),
        title: Text(l.$2, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(l.$3),
        trailing: const Icon(Icons.lock_outline, size: 18),
      ))),
    ]),
  );
}

class ConversationPage extends StatefulWidget {
  final Future<void> Function() onWordLearned;
  const ConversationPage({super.key, required this.onWordLearned});
  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final speech = stt.SpeechToText();
  final tts = FlutterTts();
  final input = TextEditingController();
  bool listening = false;
  bool available = false;
  String recognized = '';
  final messages = <Map<String, String>>[
    {'who': 'teacher', 'text': 'Hello! I am your English teacher. What is your name?'},
    {'who': 'note', 'text': 'مرحباً! أنا مدرسك. ما اسمك؟ حاول الإجابة بالإنجليزية.'},
  ];

  @override
  void initState() { super.initState(); _initSpeech(); }
  Future<void> _initSpeech() async {
    available = await speech.initialize();
    if (mounted) setState(() {});
  }
  Future<void> _speak(String text) async {
    await tts.setLanguage('en-US');
    await tts.setSpeechRate(0.42);
    await tts.speak(text);
  }
  Future<void> _toggleMic() async {
    if (!available) {
      _show('تعذر تشغيل التعرف على الصوت. تحقق من صلاحية الميكروفون وإعدادات اللغة.');
      return;
    }
    if (listening) {
      await speech.stop();
      setState(() => listening = false);
    } else {
      setState(() { listening = true; recognized = ''; });
      await speech.listen(localeId: 'en_US', onResult: (r) {
        setState(() => recognized = r.recognizedWords);
        if (r.finalResult) setState(() => listening = false);
      });
    }
  }
  void _show(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  void _send() async {
    final text = input.text.trim().isNotEmpty ? input.text.trim() : recognized.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add({'who': 'you', 'text': text});
      messages.add({'who': 'note', 'text': 'تم تسجيل إجابتك في هذه النسخة التجريبية. ربط المحاور الذكي سيجعل الردود حوارية ومخصصة.'});
      input.clear(); recognized = '';
    });
    await widget.onWordLearned();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('المحادثة المباشرة'), actions: [
      IconButton(onPressed: () => _show('سيتم حفظ الجلسات تلقائياً بعد ربط الحساب وقاعدة البيانات.'), icon: const Icon(Icons.bookmark_outline))
    ]),
    body: Column(children: [
      Container(width: double.infinity, color: const Color(0xFFE8F2F5), padding: const EdgeInsets.all(12),
        child: const Text('تدرّب على الإنجليزية. يمكنك التحدث أو الكتابة. المحادثة الصوتية الذكية قيد الربط في المرحلة التالية.',
          textAlign: TextAlign.center, style: TextStyle(color: navy))),
      Expanded(child: ListView.builder(padding: const EdgeInsets.all(14), itemCount: messages.length,
        itemBuilder: (context, i) {
          final m = messages[i]; final isYou = m['who'] == 'you'; final isNote = m['who'] == 'note';
          return Align(alignment: isYou ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(margin: const EdgeInsets.symmetric(vertical: 5), padding: const EdgeInsets.all(12),
              constraints: const BoxConstraints(maxWidth: 310),
              decoration: BoxDecoration(
                color: isYou ? const Color(0xFFDDF3EB) : (isNote ? const Color(0xFFECEFF2) : Colors.white),
                borderRadius: BorderRadius.circular(15)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(isYou ? 'أنت' : (isNote ? 'مساعدة بالعربية' : 'المعلم'), style: const TextStyle(fontSize: 11, color: Colors.black54)),
                const SizedBox(height: 4), Text(m['text']!, textDirection: isNote ? TextDirection.rtl : TextDirection.ltr),
                if (!isYou && !isNote) Align(alignment: Alignment.centerLeft,
                  child: IconButton(onPressed: () => _speak(m['text']!), icon: const Icon(Icons.volume_up, color: teal))),
              ]),
            ));
        })),
      if (recognized.isNotEmpty) Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text('سمعت: $recognized')),
      Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 14), child: Row(children: [
        IconButton.filledTonal(onPressed: _toggleMic, icon: Icon(listening ? Icons.stop : Icons.mic),
          style: IconButton.styleFrom(backgroundColor: listening ? Colors.red.shade100 : const Color(0xFFDDF3EB))),
        const SizedBox(width: 8),
        Expanded(child: TextField(controller: input, textDirection: TextDirection.ltr,
          decoration: const InputDecoration(hintText: 'اكتب إجابتك بالإنجليزية', border: OutlineInputBorder(), isDense: true))),
        const SizedBox(width: 8),
        IconButton.filled(onPressed: _send, icon: const Icon(Icons.send), style: IconButton.styleFrom(backgroundColor: navy)),
      ])),
    ]),
  );
}

class ProgressPage extends StatelessWidget {
  final String level; final int words;
  const ProgressPage({super.key, required this.level, required this.words});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تقدمي')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Card(elevation: 0, child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('مستواك الحالي'), const SizedBox(height: 8),
        Text(level, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: navy)),
        const SizedBox(height: 15), const LinearProgressIndicator(value: 0.08, minHeight: 9),
        const SizedBox(height: 8), const Text('سيتم تحديث المستوى بعد اختبارات تحديد المستوى.'),
      ]))),
      Card(elevation: 0, child: ListTile(leading: const Icon(Icons.translate, color: teal), title: const Text('الكلمات المسجلة'), trailing: Text('$words'))),
      const Card(elevation: 0, child: ListTile(leading: Icon(Icons.history), title: Text('آخر جلسة'), subtitle: Text('سيظهر سجل الجلسات بعد تفعيل الحفظ السحابي.'))),
    ]),
  );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الإعدادات')),
    body: ListView(children: const [
      ListTile(leading: Icon(Icons.language), title: Text('لغة الواجهة'), subtitle: Text('العربية')),
      ListTile(leading: Icon(Icons.volume_up), title: Text('صوت المدرس'), subtitle: Text('سيتم توفير خيارات الأصوات لاحقاً')),
      ListTile(leading: Icon(Icons.school_outlined), title: Text('هدف التعلم'), subtitle: Text('من الصفر إلى الاحتراف')),
      ListTile(leading: Icon(Icons.info_outline), title: Text('عن متقن'), subtitle: Text('الإصدار التجريبي 0.1.0')),
    ]),
  );
}

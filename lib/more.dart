import 'package:adhan/adhan.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:quran/quran.dart' as quran;

const big = TextStyle(fontSize: 22, height: 2);
void open(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));

class MoreMenu extends StatelessWidget {
  const MoreMenu({super.key});
  @override
  Widget build(BuildContext context) => Column(children: [
        for (final (title, icon, page) in const [
          ('المصحف والتلاوة', Icons.menu_book, SurahList()),
          ('ختمة القرآن', Icons.flag, Khatma()),
          ('أذكار يومك', Icons.wb_sunny, Adhkar()),
          ('مواقيت الصلاة', Icons.access_time, Prayers()),
        ])
          Card(child: ListTile(leading: Icon(icon), title: Text(title), onTap: () => open(context, page))),
      ]);
}

class SurahList extends StatefulWidget {
  const SurahList({super.key});
  @override
  State<SurahList> createState() => _SurahListState();
}

class _SurahListState extends State<SurahList> {
  final player = AudioPlayer();
  int? playing;

  @override
  void initState() {
    super.initState();
    player.onPlayerComplete.listen((_) => setState(() => playing = null));
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> toggle(int s) async {
    final stop = playing == s;
    setState(() => playing = stop ? null : s);
    await player.stop();
    if (!stop) await player.play(UrlSource(quran.getAudioURLBySurah(s)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('المصحف')),
        body: ListView.builder(
          itemCount: 114,
          itemBuilder: (c, i) => ListTile(
            leading: Text('${i + 1}'),
            title: Text(quran.getSurahNameArabic(i + 1)),
            trailing: IconButton(icon: Icon(playing == i + 1 ? Icons.stop : Icons.play_arrow), onPressed: () => toggle(i + 1)),
            onTap: () => open(c, Reader(quran.getPageNumber(i + 1, 1))),
          ),
        ),
      );
}

class Reader extends StatelessWidget {
  final int start;
  const Reader(this.start, {super.key});

  String text(int page) {
    final out = StringBuffer();
    for (final d in quran.getPageData(page)) {
      final s = d['surah'] as int;
      for (var v = d['start'] as int; v <= (d['end'] as int); v++) {
        if (v == 1) {
          out.write('\n﴿ سورة ${quran.getSurahNameArabic(s)} ﴾\n');
          if (s != 1 && s != 9) out.write('${quran.basmala}\n');
        }
        out.write('${quran.getVerse(s, v, verseEndSymbol: true)} ');
      }
    }
    return out.toString().trim();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('اسحب للصفحة التالية')),
        body: PageView.builder(
          controller: PageController(initialPage: start - 1),
          itemCount: 604,
          itemBuilder: (_, i) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [Text(text(i + 1), textAlign: TextAlign.center, style: big), Text('${i + 1}')]),
          ),
        ),
      );
}

class Khatma extends StatefulWidget {
  const Khatma({super.key});
  @override
  State<Khatma> createState() => _KhatmaState();
}

class _KhatmaState extends State<Khatma> {
  int days = 30, page = 1;

  @override
  void initState() {
    super.initState();
    () async {
      days = await HomeWidget.getWidgetData<int>('k_days') ?? 30;
      page = await HomeWidget.getWidgetData<int>('k_page') ?? 1;
      if (mounted) setState(() {});
    }();
  }

  void save() {
    setState(() {});
    HomeWidget.saveWidgetData('k_days', days);
    HomeWidget.saveWidgetData('k_page', page);
  }

  @override
  Widget build(BuildContext context) {
    final end = (page + (604 / days).ceil() - 1).clamp(1, 604);
    return Scaffold(
      appBar: AppBar(title: const Text('ختمة القرآن')),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        SegmentedButton<int>(
          segments: [for (final d in [10, 30, 60]) ButtonSegment(value: d, label: Text('$d يوم'))],
          selected: {days},
          onSelectionChanged: (s) {
            days = s.first;
            save();
          },
        ),
        const SizedBox(height: 24),
        Text('ورد اليوم: من صفحة $page إلى $end', textAlign: TextAlign.center, style: big),
        LinearProgressIndicator(value: (page - 1) / 604),
        const SizedBox(height: 24),
        FilledButton(onPressed: () => open(context, Reader(page)), child: const Text('اقرأ الورد')),
        OutlinedButton(
          onPressed: () {
            page = end >= 604 ? 1 : end + 1;
            save();
          },
          child: const Text('أتممت الورد'),
        ),
      ]),
    );
  }
}

class Adhkar extends StatelessWidget {
  const Adhkar({super.key});

  @override
  Widget build(BuildContext context) {
    final kursi = (quran.getVerse(2, 255), 1);
    final three = [
      for (final s in [112, 113, 114])
        ([for (var v = 1; v <= quran.getVerseCount(s); v++) quran.getVerse(s, v, verseEndSymbol: true)].join(' '), 3)
    ];
    const sayyid = 'اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي وأبوء بذنبي فاغفر لي، فإنه لا يغفر الذنوب إلا أنت';
    const bism = 'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم';
    const tahlil = 'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير';
    final tabs = <String, List<(String, int)>>{
      'الصباح': [kursi, ...three, ('أصبحنا وأصبح الملك لله، والحمد لله، $tahlil', 1), (sayyid, 1), (bism, 3), ('سبحان الله وبحمده', 100)],
      'المساء': [kursi, ...three, ('أمسينا وأمسى الملك لله، والحمد لله، $tahlil', 1), (sayyid, 1), (bism, 3), ('أعوذ بكلمات الله التامات من شر ما خلق', 3)],
      'بعد الصلاة': [('أستغفر الله', 3), ('اللهم أنت السلام ومنك السلام، تباركت يا ذا الجلال والإكرام', 1), ('سبحان الله', 33), ('الحمد لله', 33), ('الله أكبر', 33), (tahlil, 1), kursi],
      'النوم': [kursi, ('باسمك اللهم أموت وأحيا', 1), ('اللهم قني عذابك يوم تبعث عبادك', 3), ('سبحان الله', 33), ('الحمد لله', 33), ('الله أكبر', 34)],
    };
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(title: const Text('أذكار يومك'), bottom: TabBar(tabs: [for (final t in tabs.keys) Tab(text: t)])),
        body: TabBarView(children: [
          for (final list in tabs.values) ListView(children: [for (final (t, n) in list) Dhikr(t, n)])
        ]),
      ),
    );
  }
}

class Dhikr extends StatefulWidget {
  final String text;
  final int count;
  const Dhikr(this.text, this.count, {super.key});
  @override
  State<Dhikr> createState() => _DhikrState();
}

class _DhikrState extends State<Dhikr> with AutomaticKeepAliveClientMixin {
  int done = 0;
  @override
  bool get wantKeepAlive => true;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Card(
      child: InkWell(
        onTap: () => setState(() {
          if (done < widget.count) done++;
        }),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Text(widget.text, textAlign: TextAlign.center, style: big),
            Text(done >= widget.count ? '✓ تم' : '$done من ${widget.count}'),
          ]),
        ),
      ),
    );
  }
}

class Prayers extends StatefulWidget {
  const Prayers({super.key});
  @override
  State<Prayers> createState() => _PrayersState();
}

class _PrayersState extends State<Prayers> {
  static const cities = {
    'القاهرة': (30.04, 31.24),
    'الإسكندرية': (31.20, 29.92),
    'أسيوط': (27.18, 31.18),
    'أسوان': (24.09, 32.90),
  };
  String city = 'القاهرة';

  @override
  Widget build(BuildContext context) {
    final (lat, lon) = cities[city]!;
    final t = PrayerTimes.today(Coordinates(lat, lon), CalculationMethod.egyptian.getParameters());
    return Scaffold(
      appBar: AppBar(title: const Text('مواقيت الصلاة')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButton<String>(
          isExpanded: true,
          value: city,
          items: [for (final c in cities.keys) DropdownMenuItem(value: c, child: Text(c))],
          onChanged: (c) => setState(() => city = c!),
        ),
        for (final (name, time) in [('الفجر', t.fajr), ('الشروق', t.sunrise), ('الظهر', t.dhuhr), ('العصر', t.asr), ('المغرب', t.maghrib), ('العشاء', t.isha)])
          ListTile(title: Text(name), trailing: Text(TimeOfDay.fromDateTime(time).format(context), style: big)),
        const Text('السنن الرواتب: ركعتان قبل الفجر، وأربع قبل الظهر وركعتان بعده، وركعتان بعد المغرب، وركعتان بعد العشاء.'),
      ]),
    );
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'more.dart';
import 'package:home_widget/home_widget.dart';
import 'package:image_picker/image_picker.dart';

const ayat = [
  'الَّذِينَ إِذَا أَصَابَتْهُم مُّصِيبَةٌ قَالُوا إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ (البقرة ١٥٦)',
  'فَاذْكُرُونِي أَذْكُرْكُمْ (البقرة ١٥٢)',
  'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ (الرعد ٢٨)',
  'إِنَّ اللَّهَ مَعَ الصَّابِرِينَ (البقرة ١٥٣)',
  'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا (الشرح ٥)',
];
const adhkar = [
  'سبحان الله وبحمده، سبحان الله العظيم',
  'أستغفر الله العظيم وأتوب إليه',
  'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير',
  'لا حول ولا قوة إلا بالله',
  'اللهم صل وسلم على نبينا محمد',
];
const duas = [
  'اللهم اغفر ل{h} وارحم{h}، وعاف{h} واعف عن{h}',
  'اللهم ابن ل{h} بيتا في الجنة',
  'اللهم اجعل قبر{h} روضة من رياض الجنة',
  'اللهم أكرم نزل{h} ووسع مدخل{h}',
];
const cards = {'ayah': ('آية', 'AyahWidget'), 'dhikr': ('ذكر', 'DhikrWidget'), 'dua': ('دعاء', 'DuaWidget')};

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HomeWidget.setAppGroupId('group.com.example.athar');
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xFF0F5257)),
    builder: (c, w) => Directionality(textDirection: TextDirection.rtl, child: w!),
    home: const Home(),
  ));
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  final name = TextEditingController();
  bool female = false;
  String? photo;
  Map<String, int> idx = {'ayah': 0, 'dhikr': 0, 'dua': 0};

  List<String> list(String k) => switch (k) {
        'ayah' => ayat,
        'dhikr' => adhkar,
        _ => duas.map((d) => d.replaceAll('{h}', female ? 'ها' : 'ه')).toList(),
      };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) load();
  }

  Future<void> load() async {
    name.text = await HomeWidget.getWidgetData<String>('name') ?? '';
    female = await HomeWidget.getWidgetData<bool>('female') ?? false;
    photo = await HomeWidget.getWidgetData<String>('photo');
    for (final k in cards.keys) {
      idx[k] = await HomeWidget.getWidgetData<int>('idx_$k') ?? 0;
    }
    await save();
  }

  Future<void> save() async {
    setState(() {});
    await HomeWidget.saveWidgetData('name', name.text);
    await HomeWidget.saveWidgetData('female', female);
    await HomeWidget.saveWidgetData('photo', photo);
    for (final k in cards.keys) {
      await HomeWidget.saveWidgetData('list_$k', jsonEncode(list(k)));
      await HomeWidget.saveWidgetData('idx_$k', idx[k]);
      await HomeWidget.updateWidget(androidName: cards[k]!.$2, iOSName: cards[k]!.$2);
    }
  }

  Future<void> pick() async {
    final f = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 400,
      maxHeight: 400,
      imageQuality: 75,
    );
    if (f == null) return;
    photo = base64Encode(await f.readAsBytes());
    await save();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('أثر طيب')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Center(
            child: GestureDetector(
              onTap: pick,
              child: CircleAvatar(
                radius: 70,
                backgroundImage: photo == null ? null : MemoryImage(base64Decode(photo!)),
                child: photo == null ? const Text('أضف صورة') : null,
              ),
            ),
          ),
          TextField(
            controller: name,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(hintText: 'اسم المتوفى'),
            onSubmitted: (_) => save(),
            onTapOutside: (_) {
              FocusScope.of(context).unfocus();
              save();
            },
          ),
          SwitchListTile(
            title: const Text('المتوفاة أنثى'),
            value: female,
            onChanged: (v) {
              female = v;
              save();
            },
          ),
          TextButton.icon(
            icon: const Icon(Icons.copy),
            label: const Text('انسخ الدعاء للمشاركة'),
            onPressed: () => Clipboard.setData(
              ClipboardData(
                text: '${name.text}\n${list('dua')[idx['dua']! % duas.length]}',
              ),
            ),
          ),
          const MoreMenu(),
          for (final k in cards.keys)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Text(
                    list(k)[idx[k]! % list(k).length],
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, height: 1.8),
                  ),
                  FilledButton.tonal(
                    onPressed: () {
                      idx[k] = idx[k]! + 1;
                      save();
                    },
                    child: Text('${cards[k]!.$1} آخر'),
                  ),
                ]),
              ),
            ),
        ]),
      );
}

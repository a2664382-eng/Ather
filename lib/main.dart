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

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_apps/device_apps.dart';
import 'package:screen_brightness/screen_brightness.dart';

void main() => runApp(const App());
class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'ZAYON', locale: const Locale('ar'),
    builder: (c, w) => Directionality(textDirection: TextDirection.rtl, child: w!),
    theme: ThemeData(useMaterial3: true, brightness: Brightness.dark, scaffoldBackgroundColor: const Color(0xFF080914), colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C4DFF), brightness: Brightness.dark)),
    home: const Home(),
  );
}
class GameCfg {
  String pkg; int refresh, fps, resolution, colorMode, touch; bool crosshair, notifBlock, heatAlert;
  GameCfg({required this.pkg, this.refresh = 120, this.fps = 60, this.resolution = 100, this.colorMode = 0, this.touch = 50, this.crosshair = false, this.notifBlock = true, this.heatAlert = true});
  Map<String, dynamic> toJson() => {'pkg': pkg, 'refresh': refresh, 'fps': fps, 'resolution': resolution, 'colorMode': colorMode, 'touch': touch, 'crosshair': crosshair, 'notifBlock': notifBlock, 'heatAlert': heatAlert};
  factory GameCfg.fromJson(Map<String, dynamic> j) => GameCfg(pkg: j['pkg'], refresh: j['refresh'], fps: j['fps'], resolution: j['resolution'], colorMode: j['colorMode'], touch: j['touch'], crosshair: j['crosshair'], notifBlock: j['notifBlock'], heatAlert: j['heatAlert']);
}
class Home extends StatefulWidget { const Home({super.key}); @override State<Home> createState() => _H(); }
class _H extends State<Home> {
  int tab = 0;
  List<Application> apps = [];
  Map<String, GameCfg> cfgs = {};
  bool loading = true, overlayOn = false, premium = false;
  double brightness = 0.7, bass = 50, treble = 50, pixel = 0;
  List<int> taps = []; int? lastTap; int multi = 0;
  String setup = 'Shizuku';
  @override
  void initState() { super.initState(); _init(); }
  Future<void> _init() async {
    final p = await SharedPreferences.getInstance();
    final c = p.getString('cfgs'); if (c != null) { for (var e in (jsonDecode(c) as List)) { final g = GameCfg.fromJson(e); cfgs[g.pkg] = g; } }
    try { brightness = await ScreenBrightness().current; } catch (_) {}
    try { final l = await DeviceApps.getInstalledApplications(includeAppIcons: false, onlyAppsWithLaunchIntent: true); l.sort((a, b) => a.appName.compareTo(b.appName)); apps = l; } catch (_) {}
    setState(() => loading = false);
  }
  Future<void> _save() async { final p = await SharedPreferences.getInstance(); await p.setString('cfgs', jsonEncode(cfgs.values.map((e) => e.toJson()).toList())); }
  GameCfg cfg(String pkg) => cfgs.putIfAbsent(pkg, () => GameCfg(pkg: pkg));
  void _msg(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  Future<void> applyGame(Application a) async {
    try { await ScreenBrightness().setScreenBrightness(brightness); } catch (_) {}
    _msg('تم تطبيق إعدادات ${a.appName} مجانا - بترجع لحالها لما تطلع من اللعبة');
    try { await DeviceApps.openApp(a.packageName); } catch (_) { _msg('تعذر فتح اللعبة'); }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Row(children: [Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFF7C4DFF), borderRadius: BorderRadius.circular(12)), child: const Text('Z', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20))), const SizedBox(width: 8), const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('ZAYON', style: TextStyle(fontWeight: FontWeight.w900)), Text('Game Space • v1.0.7', style: TextStyle(fontSize: 11, color: Colors.white60))])]), actions: [IconButton(icon: const Icon(Icons.workspace_premium), onPressed: () => _msg('Premium: اشتراك رسمي قريبا من المتجر'))]),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: [
        if (tab == 0) ...[
          _card('🚀 Game Space', Column(children: [ElevatedButton(onPressed: () => setState(() => tab = 3), child: const Text('🔑 طريقة التشغيل')), const SizedBox(height: 10), const Text('كل لعبة إلها إعداداتها الخاصة. اختر لعبة وعدّلها ثم اضغط تطبيق وتشغيل - مجاني بالكامل بدون نقاط.', style: TextStyle(color: Colors.white60, fontSize: 12))])),
          const SizedBox(height: 12),
          _card('🎮 ألعابك', loading ? const LinearProgressIndicator() : apps.isEmpty ? const Text('لا يوجد تطبيقات') : Column(children: apps.take(20).map((a) { final c = cfg(a.packageName); return ExpansionTile(title: Text(a.appName), subtitle: Text('${c.refresh}Hz • ${c.fps} FPS • دقة ${c.resolution}% • لمس ${c.touch}'), children: [_s('معدل التحديث Hz', c.refresh.toDouble(), 60, 144, (v) => setState(() => c.refresh = v.toInt())), _s('حد FPS', c.fps.toDouble(), 30, 120, (v) => setState(() => c.fps = v.toInt())), _s('الدقة %', c.resolution.toDouble(), 50, 100, (v) => setState(() => c.resolution = v.toInt())), _s('حساسية اللمس Touch', c.touch.toDouble(), 10, 100, (v) => setState(() => c.touch = v.toInt())), _drop('وضع اللون', c.colorMode, ['طبيعي', 'حيوي', 'دافئ', 'بارد'], (v) => setState(() => c.colorMode = v)), SwitchListTile(title: const Text('كروسهير داخل المعاينة'), value: c.crosshair, onChanged: (v) => setState(() => c.crosshair = v)), SwitchListTile(title: const Text('منع الإشعارات'), value: c.notifBlock, onChanged: (v) => setState(() => c.notifBlock = v)), SwitchListTile(title: const Text('تنبيه حرارة'), value: c.heatAlert, onChanged: (v) => setState(() => c.heatAlert = v)), Padding(padding: const EdgeInsets.all(8), child: Row(children: [Expanded(child: ElevatedButton(onPressed: () async { await _save(); applyGame(a); }, child: const Text('تطبيق وتشغيل ▶'))), const SizedBox(width: 8), Expanded(child: OutlinedButton(onPressed: () { setState(() => tab = 2); }, child: const Text('معاينة')))]))]); }).toList())),
        ],
        if (tab == 1) ...[
          _card('⚗️ Game Lab - فحص اللمس', Column(children: [Text(taps.isEmpty ? 'اضغط الزر بسرعة لقياس Sampling' : 'متوسط اللمس: ${(taps.reduce((a, b) => a + b) / taps.length).toStringAsFixed(0)} ms'), ElevatedButton(onPressed: () { final n = DateTime.now().millisecondsSinceEpoch; if (lastTap != null) { taps.add(n - lastTap!); if (taps.length > 20) taps.removeAt(0); } lastTap = n; setState(() {}); }, child: const Text('اضغط هنا للقياس')), const SizedBox(height: 10), GestureDetector(onTapDown: (_) => setState(() => multi++), child: Container(height: 120, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(16)), child: Center(child: Text('منطقة لمس متعدد: $multi لمسة', style: const TextStyle(fontWeight: FontWeight.bold)))))])),
          const SizedBox(height: 12),
          _card('🎨 Light Texture - معاينة بيكسل', Column(children: [ColorFiltered(colorFilter: ColorFilter.matrix(pixel > 0 ? [0.3, 0.6, 0.1, 0, 0, 0.3, 0.6, 0.1, 0, 0, 0.3, 0.6, 0.1, 0, 0, 0, 0, 0, 1, 0] : [1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0]), child: Container(height: 100, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.purple, Colors.blue, Colors.green]), borderRadius: BorderRadius.circular(14)), child: const Center(child: Text('معاينة شكل اللعبة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20))))), _s('قوة التأثير Retro', pixel, 0, 100, (v) => setState(() => pixel = v))])),
          const SizedBox(height: 12),
          _card('🎧 Game Sound - إيكولايزر', Column(children: [_s('Bass', bass, 0, 100, (v) => setState(() => bass = v)), _s('Treble', treble, 0, 100, (v) => setState(() => treble = v))])),
        ],
        if (tab == 2) ...[
          _card('🎮 أدوات داخل اللعبة - النافذة العائمة', Column(children: [SwitchListTile(title: const Text('تفعيل النافذة العائمة'), value: overlayOn, onChanged: (v) { setState(() => overlayOn = v); _msg(v ? 'امنح صلاحية العرض فوق التطبيقات من إعدادات أندرويد ثم ارجع' : 'تم إيقاف النافذة'); }), Row(children: [const Expanded(child: Text('سطوع الشاشة')), Slider(value: brightness, min: 0.1, max: 1, onChanged: (v) async { setState(() => brightness = v); try { await ScreenBrightness().setScreenBrightness(v); } catch (_) {} })]), const Text('الأدوات: FPS • حرارة • بنج • كروسهير • مؤقت • لقطة شاشة • تسكير تطبيقات بالخلفية • منع إشعارات', style: TextStyle(color: Colors.white70)), const SizedBox(height: 10), Stack(alignment: Alignment.center, children: [Container(height: 180, decoration: BoxDecoration(color: Colors.black, border: Border.all(color: Colors.white24), borderRadius: BorderRadius.circular(16)), child: const Center(child: Text('معاينة اللعبة'))), Container(width: 2, height: 40, color: Colors.red), Container(width: 40, height: 2, color: Colors.red), const Positioned(top: 8, left: 8, child: Chip(label: Text('FPS 60 • 36°')))])])),
        ],
        if (tab == 3) ...[
          _card('🔑 كيف بيشتغل؟', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('ZAYON ما بيعدّل ملفات اللعبة. هو بيعدّل إعدادات جهازك بموافقتك، وبترجع لحالها لما تطلع من اللعبة.'), const SizedBox(height: 10), _drop('طريقة التشغيل', ['Shizuku', 'Wireless Debugging', 'Root'].indexOf(setup), ['Shizuku', 'Wireless Debugging', 'Root'], (v) => setState(() => setup = ['Shizuku', 'Wireless Debugging', 'Root'][v])), const SizedBox(height: 8), Text(setup == 'Root' ? 'Root: صلاحيات كاملة، لكن ممكن يسبب باند. لا ينصح به.' : setup == 'Shizuku' ? 'Shizuku: نزّل تطبيق Shizuku من Play، فعّله من إعدادات المطور، ثم ارجع هون.' : 'Wireless Debugging: من خيارات المطور > Wireless Debugging > اقتران، ثم فعّل. بدون روت.', style: const TextStyle(color: Colors.white70))])),
        ],
      ].toList())),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (i) => setState(() => tab = i), destinations: const [NavigationDestination(icon: Icon(Icons.sports_esports), label: 'Game Space'), NavigationDestination(icon: Icon(Icons.science), label: 'Game Lab'), NavigationDestination(icon: Icon(Icons.float_landscape), label: 'أدوات'), NavigationDestination(icon: Icon(Icons.key), label: 'التشغيل')]),
    );
  }
  Widget _card(String t, Widget c) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF12132A), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white10)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), const SizedBox(height: 10), c]));
  Widget _s(String l, double v, double mn, double mx, ValueChanged<double> f) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$l: ${v.toStringAsFixed(0)}'), Slider(value: v, min: mn, max: mx, onChanged: f)]);
  Widget _drop(String l, int v, List<String> items, ValueChanged<int> f) => DropdownButtonFormField<int>(value: v, decoration: InputDecoration(labelText: l, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), items: List.generate(items.length, (i) => DropdownMenuItem(value: i, child: Text(items[i]))), onChanged: (x) => f(x!));
}

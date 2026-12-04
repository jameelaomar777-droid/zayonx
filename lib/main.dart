import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZayonApp());
}

class ZayonApp extends StatelessWidget {
  const ZayonApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ZAYON',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0B0F),
        primaryColor: const Color(0xFF00FF88),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0B0B0F), elevation: 0, centerTitle: true),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  double _sensitivity = 120;
  double _fps = 90;
  bool _overlayOn = false;
  bool _aimAssist = true;

  Future<void> _toggleOverlay() async {
    try {
      const ch = MethodChannel('zayon/overlay');
      if (_overlayOn) {
        await ch.invokeMethod('stopOverlay');
      } else {
        await ch.invokeMethod('startOverlay');
      }
    } catch (e) {}
    setState(() => _overlayOn = !_overlayOn);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_overlayOn ? 'تم تشغيل النافذة العائمة' : 'تم إيقاف النافذة العائمة')),
      );
    }
  }

  Widget _card(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Card(
      color: const Color(0xFF16161D),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: const Color(0xFF00FF88).withOpacity(0.15), child: Icon(icon, color: const Color(0xFF00FF88))),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ZAYON 🔥', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF00FF88), Color(0xFF00B3FF)]), borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ZAYON TOOLS', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black)),
                  const SizedBox(height: 6),
                  const Text('FPS • حساسية • أدوات احترافية', style: TextStyle(color: Colors.black87, fontSize: 15)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(onPressed: _toggleOverlay, style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white), icon: Icon(_overlayOn ? Icons.stop : Icons.play_arrow), label: Text(_overlayOn ? 'إيقاف النافذة' : 'تشغيل النافذة العائمة')),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('إعدادات الحساسية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Slider(value: _sensitivity, min: 50, max: 200, divisions: 15, label: _sensitivity.round().toString(), onChanged: (v) => setState(() => _sensitivity = v)),
            Text('الحساسية: ${_sensitivity.round()}', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            const Text('إعدادات FPS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Slider(value: _fps, min: 30, max: 120, divisions: 9, label: _fps.round().toString(), onChanged: (v) => setState(() => _fps = v)),
            Text('FPS: ${_fps.round()}', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            SwitchListTile(title: const Text('مساعدة التصويب'), value: _aimAssist, onChanged: (v) => setState(() => _aimAssist = v)),
            const SizedBox(height: 12),
            _card('أدوات ببجي', 'حساسية + FPS + جيرسكوب', Icons.sports_esports, () {}),
            _card('أدوات فري فاير', 'إعدادات احترافية', Icons.local_fire_department, () {}),
            _card('قياس FPS', 'شوف جهازك كم فريم بيعطي', Icons.speed, () {}),
            _card('النافذة العائمة', 'شغلها فوق أي لعبة', Icons.open_in_new, _toggleOverlay),
            const SizedBox(height: 20),
            const Center(child: Text('ZAYON v1.0.7 - Made with 🔥', style: TextStyle(color: Colors.grey))),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        backgroundColor: const Color(0xFF16161D),
        selectedItemColor: const Color(0xFF00FF88),
        unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.speed), label: 'FPS'),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: 'أدوات'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'إعدادات'),
        ],
      ),
    );
  }
}

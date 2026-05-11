import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dictionary.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

/// The entry point for the overlay
@pragma("vm:entry-point")
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BobaOverlay());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFCE45),
          primary: const Color(0xFFFFCE45),
          secondary: const Color(0xFFE59850),
          tertiary: const Color(0xFF6B4226),
          surface: Colors.white,
          onPrimary: const Color(0xFF6B4226), // Deep brown text for better contrast on yellow
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFDF5), // Warm creamy background
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFFDF5),
          foregroundColor: Color(0xFF6B4226),
          elevation: 0,
          titleTextStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Color(0xFF6B4226),
          ),
        ),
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
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("ACHI Messenger"), centerTitle: true),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 2) {
            _launchURL("https://achedutainment.com");
          } else {
            setState(() => _currentIndex = index);
          }
        },
        selectedItemColor: const Color(0xFF6B4226),
        unselectedItemColor: const Color(0xFF828282),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Beranda"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Komunitas"),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle), label: "Tambah Kata"),
        ],
      ),
    );
  }

  int _currentIndex = 0;

  Widget _buildBody() {
    if (_currentIndex == 1) return _buildCommunitySection();
    return _buildHomeSection();
  }

  Widget _buildHomeSection() {
    return SingleChildScrollView(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            const Icon(Icons.face_retouching_natural, size: 100, color: Color(0xFF6B4226)),
            const SizedBox(height: 20),
            const Text(
              "ACHI",
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                color: Color(0xFF6B4226),
                letterSpacing: 2.0,
              ),
            ),
            const Text(
              "Active Communication Hub",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFFE59850),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(25.0),
              child: Text(
                "Ayo panggil ACHI! Hub komunikasi aktif yang akan membantumu memahami bahasa lintas generasi (Gen Z & Milenial) dengan penuh keceriaan. ✨",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF828282),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () async {
                final bool status =
                    await FlutterOverlayWindow.isPermissionGranted();
                if (!status) {
                  await FlutterOverlayWindow.requestPermission();
                } else {
                  print("DEBUG: Checking overlay status...");
                  try {
                    if (await FlutterOverlayWindow.isActive()) {
                      print("DEBUG: Overlay is already active, closing...");
                      await FlutterOverlayWindow.closeOverlay();
                      await Future.delayed(const Duration(milliseconds: 200));
                    } else {
                      print("DEBUG: Attempting to show overlay...");
                      await FlutterOverlayWindow.showOverlay(
                        enableDrag: false,
                        overlayTitle: "ACHI Translator",
                        overlayContent: "ACHI is active",
                        flag: OverlayFlag.defaultFlag,
                        visibility: NotificationVisibility.visibilityPublic,
                        positionGravity: PositionGravity.auto,
                        alignment: OverlayAlignment.centerRight,
                        height: WindowSize.matchParent,
                        width: WindowSize.matchParent,
                      );
                      print("DEBUG: showOverlay command sent successfully");
                    }
                  } catch (e) {
                    print("DEBUG: EXCEPTION in overlay operation: $e");
                  }
                  setState(() {});
                }
              },
              icon: const Icon(Icons.ads_click),
              label: FutureBuilder<bool>(
                future: FlutterOverlayWindow.isActive(),
                builder: (context, snapshot) {
                  final isActive = snapshot.data ?? false;
                  return Text(
                    (isActive ? "Istirahatkan ACHI" : "Panggil ACHI").toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  );
                },
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFCE45),
                foregroundColor: const Color(0xFF6B4226),
                elevation: 10,
                shadowColor: const Color(0xFFE59850).withOpacity(0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 20,
                ),
              ),
            ),
            const SizedBox(height: 40),
            _buildActionCard(
              "Yuk Tambah Kosakata!",
              "Bantu kami memperkecil gap komunikasi antara Gen Z dan Milenial.",
              "KE WEBSITE",
              () => _launchURL("https://achedutainment.com"),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCommunitySection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Tentang Komunitas Kita",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF6B4226)),
          ),
          const SizedBox(height: 10),
          const Text(
            "ACHI (Active Communication Hub) adalah inisiatif komunitas untuk menghilangkan kesenjangan pemahaman (gap awareness) antara generasi. Kami percaya komunikasi yang baik adalah kunci keharmonisan.",
            style: TextStyle(fontSize: 15, color: Color(0xFF828282), height: 1.5),
          ),
          const SizedBox(height: 30),
          _buildInfoTile(Icons.diversity_3, "Gabung Bersama Kami", "Jadilah bagian dari relawan edukasi bahasa generasi di achedutainment.com"),
          _buildInfoTile(Icons.auto_awesome, "Misi Edukasi", "Memberikan penjelasan bahasa gaul yang jelas dan mudah dimengerti orang tua."),
          const SizedBox(height: 30),
          const Center(
            child: Text(
              "ACHEDUTAINMENT.COM",
              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE59850), letterSpacing: 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String sub) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: const Color(0xFFFFCE45), child: Icon(icon, color: const Color(0xFF6B4226))),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(sub, style: const TextStyle(fontSize: 13, color: Color(0xFF828282))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, String desc, String btn, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF6B4226).withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFCE45).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 5),
          Text(desc, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFF828282))),
          const SizedBox(height: 15),
          TextButton(onPressed: onTap, child: Text(btn, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE59850)))),
        ],
      ),
    );
  }

  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      throw Exception('Could not launch $url');
    }
  }
}

class BobaOverlay extends StatefulWidget {
  const BobaOverlay({super.key});

  @override
  State<BobaOverlay> createState() => _BobaOverlayState();
}

class _BobaOverlayState extends State<BobaOverlay> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFCE45),
          primary: const Color(0xFFFFCE45),
          secondary: const Color(0xFFE59850),
          tertiary: const Color(0xFF6B4226),
        ),
      ),
      builder: (context, child) {
        return MediaQuery(
          // Kunci skala teks agar tidak dipengaruhi pengaturan HP
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: child!,
        );
      },
      home: const Scaffold(
        backgroundColor: Color(0x66FF0000), // Semi-transparent red
        body: Center(child: BobaOverlayContent()),
      ),
    );
  }
}

class BobaOverlayContent extends StatefulWidget {
  const BobaOverlayContent({super.key});

  @override
  State<BobaOverlayContent> createState() => _BobaOverlayContentState();
}

class _BobaOverlayContentState extends State<BobaOverlayContent> {
  @override
  void initState() {
    super.initState();
    print("DEBUG: BobaOverlayContent initState called - Boba is alive!");
  }

  bool isExpanded = false;
  final TextEditingController _controller = TextEditingController();
  String _result = "";
  BobaMode _currentMode = BobaMode.genZ; // Mode default

  void _toggleExpand() async {
    setState(() {
      isExpanded = !isExpanded;
    });

    print("DEBUG: Toggling expand. IsExpanded: $isExpanded");
    if (isExpanded) {
      await FlutterOverlayWindow.resizeOverlay(300, 450, true);
      await FlutterOverlayWindow.updateFlag(OverlayFlag.focusPointer);
    } else {
      await FlutterOverlayWindow.updateFlag(OverlayFlag.defaultFlag);
      await FlutterOverlayWindow.resizeOverlay(WindowSize.matchParent, WindowSize.matchParent, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency, // Gunakan transparansi penuh
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: isExpanded ? 300 : 120,
          height: isExpanded ? 450 : 120,
          decoration: BoxDecoration(
            gradient: isExpanded
                ? null
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.yellow, Colors.orange], // Bright contrast
                  ),
            color: isExpanded ? Colors.white : Colors.green, // Solid color fallback
            borderRadius: BorderRadius.circular(isExpanded ? 30 : 30),
            boxShadow: [
              BoxShadow(
                color: (isExpanded ? Colors.black26 : const Color(0xFF6B4226).withOpacity(0.4)),
                blurRadius: isExpanded ? 30 : 15,
                spreadRadius: isExpanded ? 5 : 2,
                offset: isExpanded ? const Offset(0, 10) : Offset.zero,
              ),
            ],
            border: Border.all(
              color: isExpanded ? const Color(0xFFFFCE45) : const Color(0xFF828282).withOpacity(0.5),
              width: 1.5,
            ),
          ),
          child: isExpanded ? _buildTranslatorUI() : _buildBobaBall(),
        ),
      ),
    );
  }

  Widget _buildBobaBall() {
    return GestureDetector(
      onTap: _toggleExpand,
      child: Stack(
        alignment: Alignment.center, // Pastikan semua di tengah stack
        children: [
          // Efek kilauan cahaya (Glass Effect)
          Positioned(
            top: 8,
            left: 14,
            child: Container(
              width: 25,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: const BorderRadius.all(Radius.elliptical(25, 12)),
              ),
            ),
          ),
          // Isi Boba
          Column(
            mainAxisSize: MainAxisSize.min, // SANGAT PENTING: agar tidak overflow
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.g_translate, color: Colors.white, size: 24), // Perkecil sedikit
              const SizedBox(height: 2),
              Text(
                "ACHI",
                style: TextStyle(
                  color: const Color(0xFF828282).withOpacity(0.9), // Beanie gray
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          // Tambahkan telinga kecil atau detail lucu
          if (!isExpanded)
            Positioned(
              top: -5,
              child: Row(
                children: [
                  _buildEar(true),
                  const SizedBox(width: 30),
                  _buildEar(false),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEar(bool left) {
    return Container(
      width: 15,
      height: 15,
      decoration: BoxDecoration(
        color: const Color(0xFF6B4226),
        borderRadius: BorderRadius.only(
          topLeft: left ? const Radius.circular(10) : const Radius.circular(5),
          topRight: left ? const Radius.circular(5) : const Radius.circular(10),
          bottomLeft: const Radius.circular(10),
          bottomRight: const Radius.circular(10),
        ),
      ),
    );
  }

  Widget _buildTranslatorUI() {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFCE45), Color(0xFFE59850)],
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(27),
              topRight: Radius.circular(27),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Halo, Aku ACHI! 👋",
                style: TextStyle(
                  color: Color(0xFF6B4226),
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              GestureDetector(
                onTap: _toggleExpand,
                child: const Icon(Icons.close, color: Color(0xFF6B4226), size: 22),
              ),
              const SizedBox(width: 5),
              GestureDetector(
                onTap: () => launchUrl(Uri.parse("https://achedutainment.com")),
                child: const Icon(Icons.language, color: Color(0xFF6B4226), size: 18),
              ),
            ],
          ),
        ),
        // Body
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Mode Selector
                const Text(
                  "Pilih Mode:",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text(
                          "Gen Z",
                          style: TextStyle(fontSize: 11),
                        ),
                        selected: _currentMode == BobaMode.genZ,
                        onSelected: (selected) {
                          if (selected)
                            setState(() => _currentMode = BobaMode.genZ);
                        },
                        selectedColor: const Color(0xFFFFCE45),
                        labelStyle: TextStyle(
                          color: _currentMode == BobaMode.genZ ? const Color(0xFF6B4226) : Colors.black54,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text(
                          "Milenial",
                          style: TextStyle(fontSize: 11),
                        ),
                        selected: _currentMode == BobaMode.millennial,
                        onSelected: (selected) {
                          if (selected)
                            setState(() => _currentMode = BobaMode.millennial);
                        },
                        selectedColor: const Color(0xFFFFCE45),
                        labelStyle: TextStyle(
                          color: _currentMode == BobaMode.millennial ? const Color(0xFF6B4226) : Colors.black54,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                const Text(
                  "Input Teks:",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                TextField(
                  controller: _controller,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: "Ketik sesuatu...",
                    hintStyle: const TextStyle(fontSize: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    contentPadding: const EdgeInsets.all(10),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            if (_controller.text.isEmpty) {
                              _result = "Teks kosong!";
                            } else {
                              _result = translateText(_controller.text, _currentMode);
                            }
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFCE45),
                          foregroundColor: const Color(0xFF6B4226),
                          elevation: 5,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        child: const Text("TERJEMAHKAN ✨", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          String text = _controller.text.trim();

                          if (text.isEmpty) {
                            setState(() {
                              _result = "Kotak input masih kosong! 😮\n\nSilakan tempel (paste) teks dari WhatsApp ke kotak di atas dulu.";
                            });
                            return;
                          }

                          setState(() {
                            _result = "Menghubungi Ollama Cloud... 🧠✨";
                          });

                          // Panggil AI dari Ollama Cloud
                          String aiResult = await getAISummary(text, _currentMode);

                          if (mounted) {
                            setState(() {
                              _result = aiResult;
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B4226),
                          foregroundColor: Colors.white,
                          elevation: 5,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        child: const Text("SIMPULKAN AI 🧠", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  "Hasil:",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        _result,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

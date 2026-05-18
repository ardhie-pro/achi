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
          onPrimary: const Color(
            0xFF6B4226,
          ), // Deep brown text for better contrast on yellow
        ),
        scaffoldBackgroundColor: const Color(
          0xFFFFFDF5,
        ), // Warm creamy background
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
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle),
            label: "Tambah Kata",
          ),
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
            const Icon(
              Icons.face_retouching_natural,
              size: 100,
              color: Color(0xFF6B4226),
            ),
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
                        enableDrag: true, // Bisa digeser-geser
                        overlayTitle: "ACHI Translator",
                        overlayContent: "ACHI is active",
                        flag: OverlayFlag.defaultFlag,
                        visibility: NotificationVisibility.visibilityPublic,
                        positionGravity: PositionGravity.auto,
                        alignment: OverlayAlignment.centerRight,
                        height: 70,
                        width: 70,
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
                    (isActive ? "Istirahatkan ACHI" : "Panggil ACHI")
                        .toUpperCase(),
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
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6B4226),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "ACHI (Active Communication Hub) adalah inisiatif komunitas untuk menghilangkan kesenjangan pemahaman (gap awareness) antara generasi. Kami percaya komunikasi yang baik adalah kunci keharmonisan.",
            style: TextStyle(
              fontSize: 15,
              color: Color(0xFF828282),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 30),
          _buildInfoTile(
            Icons.diversity_3,
            "Gabung Bersama Kami",
            "Jadilah bagian dari relawan edukasi bahasa generasi di achedutainment.com",
          ),
          _buildInfoTile(
            Icons.auto_awesome,
            "Misi Edukasi",
            "Memberikan penjelasan bahasa gaul yang jelas dan mudah dimengerti orang tua.",
          ),
          const SizedBox(height: 30),
          const Center(
            child: Text(
              "ACHEDUTAINMENT.COM",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFFE59850),
                letterSpacing: 2,
              ),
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
          CircleAvatar(
            backgroundColor: const Color(0xFFFFCE45),
            child: Icon(icon, color: const Color(0xFF6B4226)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF828282),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    String title,
    String desc,
    String btn,
    VoidCallback onTap,
  ) {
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
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 5),
          Text(
            desc,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF828282)),
          ),
          const SizedBox(height: 15),
          TextButton(
            onPressed: onTap,
            child: Text(
              btn,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFFE59850),
              ),
            ),
          ),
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
        backgroundColor: Colors.transparent,
        body: SafeArea(child: BobaOverlayContent()),
      ),
    );
  }
}

class BobaOverlayContent extends StatefulWidget {
  const BobaOverlayContent({super.key});

  @override
  State<BobaOverlayContent> createState() => _BobaOverlayContentState();
}

class _BobaOverlayContentState extends State<BobaOverlayContent> with WidgetsBindingObserver {
  bool isExpanded = false;
  final TextEditingController _controller = TextEditingController();
  String _result = "";
  BobaMode _currentMode = BobaMode.genZ;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    print("DEBUG: BobaOverlayContent initState called - Boba is alive!");
    // Reset state ke collapsed setiap kali overlay dibuka
    _resetToInitialState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Reset ke state awal ketika overlay kembali aktif
      _resetToInitialState();
    }
  }

  void _resetToInitialState() {
    if (mounted) {
      setState(() {
        isExpanded = false;
        _result = "";
        _controller.clear();
      });
      print("DEBUG: State reset to initial (collapsed)");
    }
  }

  void _toggleExpand() async {
    print("DEBUG: Toggle expand called. Current isExpanded: $isExpanded");

    if (!isExpanded) {
      // Expand: boba → form
      print("DEBUG: Expanding to 300x450...");
      await FlutterOverlayWindow.resizeOverlay(300, 450, false);
      await FlutterOverlayWindow.updateFlag(OverlayFlag.focusPointer);

      // Delay sebentar untuk memastikan resize selesai
      await Future.delayed(const Duration(milliseconds: 100));

      if (mounted) {
        setState(() {
          isExpanded = true;
        });
      }
      print("DEBUG: Expanded successfully");
    } else {
      // Collapse: form → boba
      print("DEBUG: Collapsing to 70x70...");

      if (mounted) {
        setState(() {
          isExpanded = false;
        });
      }

      await FlutterOverlayWindow.updateFlag(OverlayFlag.defaultFlag);
      await FlutterOverlayWindow.resizeOverlay(70, 70, true);

      // Delay dan force rebuild untuk memastikan ukuran konsisten
      await Future.delayed(const Duration(milliseconds: 150));

      if (mounted) {
        setState(() {
          // Force rebuild dengan state yang sama
        });
      }
      print("DEBUG: Collapsed successfully to 70x70");
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Safety check: jika window kecil tapi state expanded, reset ke collapsed
        if (isExpanded && (constraints.maxWidth < 200 || constraints.maxHeight < 300)) {
          print("DEBUG: Window too small for expanded mode. Auto-resetting to collapsed.");
          // Reset state tanpa animation
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _resetToInitialState();
            }
          });
          // Return collapsed view untuk sementara
          return _buildCollapsedBoba();
        }

        if (isExpanded) {
          return _buildExpandedUI();
        }
        return _buildCollapsedBoba();
      },
    );
  }

  /// Mode boba kecil - mengisi SELURUH overlay window 70x70
  Widget _buildCollapsedBoba() {
    return GestureDetector(
      onTap: () {
        print("DEBUG: Boba tapped!");
        _toggleExpand();
      },
      child: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.3, -0.4),
            radius: 0.9,
            colors: [
              Color(0xFFFFD54F),
              Color(0xFFFFB74D),
              Color(0xFFE59850),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.chat_bubble_rounded,
                color: Colors.white,
                size: 35,
              ),
              SizedBox(height: 3),
              Text(
                "ACHI",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Mode translator - panel penuh
  Widget _buildExpandedUI() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 3,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: const Color(0xFFFFCE45).withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
        border: Border.all(color: const Color(0xFFFFCE45), width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: _buildTranslatorUI(),
      ),
    );
  }

  Widget _buildEar(bool left) {
    return Container(
      width: 10,
      height: 10,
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
                child: const Icon(
                  Icons.close,
                  color: Color(0xFF6B4226),
                  size: 22,
                ),
              ),
              const SizedBox(width: 5),
              GestureDetector(
                onTap: () => launchUrl(Uri.parse("https://achedutainment.com")),
                child: const Icon(
                  Icons.language,
                  color: Color(0xFF6B4226),
                  size: 18,
                ),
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
                        backgroundColor: Colors.grey[200],
                        elevation: _currentMode == BobaMode.genZ ? 4 : 1,
                        shadowColor: const Color(0xFFFFCE45).withOpacity(0.5),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        labelStyle: TextStyle(
                          color: _currentMode == BobaMode.genZ
                              ? const Color(0xFF6B4226)
                              : Colors.black54,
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
                        backgroundColor: Colors.grey[200],
                        elevation: _currentMode == BobaMode.millennial ? 4 : 1,
                        shadowColor: const Color(0xFFFFCE45).withOpacity(0.5),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        labelStyle: TextStyle(
                          color: _currentMode == BobaMode.millennial
                              ? const Color(0xFF6B4226)
                              : Colors.black54,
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
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _controller,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: "Ketik atau paste teks di sini...",
                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[400],
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey[300]!,
                          width: 1.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey[300]!,
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFFFFCE45),
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          String text = _controller.text.trim();

                          if (text.isEmpty) {
                            setState(() {
                              _result = "Teks kosong!";
                            });
                            return;
                          }

                          // Cek apakah ada kata yang tidak dikenal di kamus
                          bool hasUnknown = hasUnknownWords(text, _currentMode);

                          // Jika ada kata yang tidak dikenal, gunakan AI untuk translate
                          if (hasUnknown) {
                            setState(() {
                              _result = "💭 ACHI sedang berpikir...";
                            });

                            String aiResult = await translateWithAI(
                              text,
                              _currentMode,
                            );

                            if (mounted) {
                              setState(() {
                                _result = aiResult;
                              });
                            }
                          } else {
                            // Jika semua kata ada di kamus, gunakan kamus biasa
                            String dictionaryResult = translateText(
                              text,
                              _currentMode,
                            );
                            setState(() {
                              _result = dictionaryResult;
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFCE45),
                          foregroundColor: const Color(0xFF6B4226),
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Text(
                          "TERJEMAHKAN ✨",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          String text = _controller.text.trim();

                          if (text.isEmpty) {
                            setState(() {
                              _result =
                                  "Kotak input masih kosong! 😮\n\nSilakan tempel (paste) teks dari WhatsApp ke kotak di atas dulu.";
                            });
                            return;
                          }

                          setState(() {
                            _result = "💭 ACHI sedang menyimpulkan...";
                          });

                          // Panggil AI dari Ollama Cloud
                          String aiResult = await getAISummary(
                            text,
                            _currentMode,
                          );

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
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Text(
                          "SIMPULKAN AI 🧠",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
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
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFDF5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFFFCE45).withOpacity(0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        _result.isEmpty
                            ? "Hasil terjemahan akan muncul di sini..."
                            : _result,
                        style: TextStyle(
                          fontSize: 13,
                          color: _result.isEmpty
                              ? Colors.grey[400]
                              : const Color(0xFF6B4226),
                          height: 1.4,
                        ),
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

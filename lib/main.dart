import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:lottie/lottie.dart';
import 'dart:convert';
import 'dart:typed_data';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notch Lottie Animator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Notch Animator Dashboard'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  static const platform = MethodChannel('com.example.como/notch_animator');
  
  bool _hasOverlayPermission = false;
  bool _isServiceRunning = false;
  String _statusMessage = "Idle";
  List<String> _animations = [];
  String _selectedAnimation = "notch_anim.json";
  bool _isLoadingList = true;

  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_isAndroid) {
      _checkPermissions();
      _loadAnimationsList();
    } else {
      _statusMessage = "Notch overlay animation requires a native Android device.";
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isAndroid) {
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    try {
      final bool hasPermission = await platform.invokeMethod('checkOverlayPermission');
      setState(() {
        _hasOverlayPermission = hasPermission;
      });
    } on PlatformException catch (e) {
      setState(() {
        _statusMessage = "Error checking permissions: ${e.message}";
      });
    }
  }

  Future<void> _loadAnimationsList() async {
    setState(() {
      _isLoadingList = true;
    });
    try {
      final List<dynamic> list = await platform.invokeMethod('getAnimationsList');
      final String selected = await platform.invokeMethod('getSelectedAnimation');
      setState(() {
        _animations = List<String>.from(list);
        _selectedAnimation = selected;
        _isLoadingList = false;
      });
    } catch (e) {
      setState(() {
        _statusMessage = "Hata oluştu: ${e.toString()}";
        _isLoadingList = false;
      });
    }
  }

  Future<void> _selectAnimation(String name) async {
    try {
      await platform.invokeMethod('setSelectedAnimation', {'name': name});
      setState(() {
        _selectedAnimation = name;
        _statusMessage = "Seçilen animasyon: $name";
      });
    } catch (e) {
      setState(() {
        _statusMessage = "Animasyon seçilemedi: $e";
      });
    }
  }

  Future<void> _requestPermission() async {
    if (!_isAndroid) return;
    try {
      final bool granted = await platform.invokeMethod('requestOverlayPermission');
      setState(() {
        _hasOverlayPermission = granted;
        if (granted) {
          _statusMessage = "Permission granted!";
        } else {
          _statusMessage = "Please enable 'Draw over other apps' in settings.";
        }
      });
    } on PlatformException catch (e) {
      setState(() {
        _statusMessage = "Error requesting permissions: ${e.message}";
      });
    }
  }

  Future<void> _startService() async {
    if (!_isAndroid) return;
    if (!_hasOverlayPermission) {
      await _requestPermission();
      final bool hasPermission = await platform.invokeMethod('checkOverlayPermission');
      if (!hasPermission) return;
    }

    try {
      final bool success = await platform.invokeMethod('startNotchService');
      setState(() {
        _isServiceRunning = success;
        if (success) {
          _statusMessage = "Overlay service started successfully.";
        } else {
          _statusMessage = "Failed to start service.";
        }
      });
    } on PlatformException catch (e) {
      setState(() {
        _statusMessage = "Error starting service: ${e.message}";
      });
    }
  }

  Future<void> _stopService() async {
    if (!_isAndroid) return;
    try {
      final bool success = await platform.invokeMethod('stopNotchService');
      setState(() {
        _isServiceRunning = !success;
        if (success) {
          _statusMessage = "Overlay service stopped.";
        } else {
          _statusMessage = "Service was not running.";
        }
      });
    } on PlatformException catch (e) {
      setState(() {
        _statusMessage = "Error stopping service: ${e.message}";
      });
    }
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _stopService,
            icon: const Icon(Icons.stop),
            label: const Text("Durdur"),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              side: BorderSide(color: Colors.red.shade700),
              foregroundColor: Colors.red.shade200,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _startService,
            icon: const Icon(Icons.play_arrow),
            label: const Text("Başlat"),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black,
              Colors.deepPurple.shade900,
              Colors.black,
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 20),
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Notch Lottie Animation Controller",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Service Status Card
                    Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.0),
                        side: BorderSide(
                          color: Colors.white.withOpacity(0.1),
                          width: 1.5,
                        ),
                      ),
                      color: Colors.white.withOpacity(0.04),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _isServiceRunning ? Colors.green : Colors.grey,
                                    boxShadow: _isServiceRunning
                                        ? [
                                            BoxShadow(
                                              color: Colors.green.withOpacity(0.6),
                                              blurRadius: 10,
                                              spreadRadius: 2,
                                            )
                                          ]
                                        : [],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  _isServiceRunning ? "AKTİF" : "PASİF",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _isServiceRunning ? Colors.green : Colors.grey,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              "Servis Durumu",
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _statusMessage,
                              style: TextStyle(
                                color: Colors.grey.shade300,
                                fontSize: 13,
                              ),
                            ),
                            const Divider(height: 32, thickness: 1),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "Üstte Gösterim İzni",
                                  style: TextStyle(fontSize: 13, color: Colors.white70),
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      _hasOverlayPermission
                                          ? Icons.check_circle
                                          : Icons.cancel,
                                      size: 18,
                                      color: _hasOverlayPermission
                                          ? Colors.greenAccent
                                          : Colors.redAccent,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _hasOverlayPermission ? "İzin Verildi" : "İzin Yok",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: _hasOverlayPermission
                                            ? Colors.greenAccent
                                            : Colors.redAccent,
                                      ),
                                    )
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    if (_isAndroid) ...[
                      if (!_hasOverlayPermission) ...[
                        ElevatedButton.icon(
                          onPressed: _requestPermission,
                          icon: const Icon(Icons.security),
                          label: const Text("Ekran Üstünde Gösterim İzni Ver"),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            backgroundColor: Colors.blueAccent.shade700,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      _buildActionButtons(),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade900.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.amber.shade800),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: Colors.amber.shade200),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "Ekran çentiği animasyonu sadece Android cihazlarda çalışır.",
                                style: TextStyle(color: Colors.amber.shade200, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),
                    const Text(
                      "Karakter Galerisi",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Kameranızın etrafına yerleştirmek istediğiniz animasyonu seçin.",
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ]),
                ),
              ),

              // Animasyon Izgarası (Grid)
              if (_isLoadingList)
                const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 60.0),
                      child: CircularProgressIndicator(color: Colors.deepPurple),
                    ),
                  ),
                )
              else if (_animations.isEmpty)
                const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.0),
                      child: Text("ogeler klasöründe animasyon bulunamadı."),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16.0,
                      crossAxisSpacing: 16.0,
                      childAspectRatio: 0.85,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final filename = index == 0 ? "notch_anim.json" : _animations[index - 1];
                        final isSelected = _selectedAnimation == filename;
                        return AnimationCard(
                          filename: filename,
                          isSelected: isSelected,
                          onTap: () => _selectAnimation(filename),
                        );
                      },
                      childCount: _animations.length + 1,
                    ),
                  ),
                ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 40),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnimationCard extends StatefulWidget {
  final String filename;
  final bool isSelected;
  final VoidCallback onTap;

  const AnimationCard({
    super.key,
    required this.filename,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<AnimationCard> createState() => _AnimationCardState();
}

class _AnimationCardState extends State<AnimationCard> {
  String? _jsonContent;
  String _displayName = "";
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadAnimationData();
  }

  @override
  void didUpdateWidget(covariant AnimationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filename != widget.filename) {
      _loadAnimationData();
    }
  }

  Future<void> _loadAnimationData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final String? content = await _MyHomePageState.platform.invokeMethod<String>(
        'getAnimationContent',
        {'name': widget.filename},
      );
      if (content != null && mounted) {
        String name = widget.filename.split('.').first;
        if (widget.filename == "notch_anim.json") {
          name = "Varsayılan";
        } else if (name.length > 10) {
          name = "${name.substring(0, 10)}...";
        }
        try {
          final decoded = jsonDecode(content);
          if (decoded is Map && decoded.containsKey('nm')) {
            name = decoded['nm'].toString();
          }
        } catch (_) {}

        setState(() {
          _jsonContent = content;
          _displayName = name;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _displayName = widget.filename == "notch_anim.json" ? "Varsayılan" : widget.filename.split('.').first;
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: widget.isSelected 
              ? Colors.deepPurple.withOpacity(0.12) 
              : Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: widget.isSelected 
                ? Colors.deepPurpleAccent 
                : Colors.white.withOpacity(0.08),
            width: widget.isSelected ? 2.0 : 1.0,
          ),
          boxShadow: widget.isSelected 
              ? [
                  BoxShadow(
                    color: Colors.deepPurple.withOpacity(0.25),
                    blurRadius: 10,
                    spreadRadius: 1,
                  )
                ] 
              : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      alignment: Alignment.center,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.deepPurple,
                              ),
                            )
                          : _hasError
                              ? Icon(Icons.error_outline, color: Colors.red.shade300)
                              : Lottie.memory(
                                  Uint8List.fromList(utf8.encode(_jsonContent!)),
                                  fit: BoxFit.contain,
                                ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    color: widget.isSelected 
                        ? Colors.deepPurple.withOpacity(0.15) 
                        : Colors.white.withOpacity(0.02),
                    child: Text(
                      _displayName,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: widget.isSelected ? FontWeight.bold : FontWeight.normal,
                        color: widget.isSelected ? Colors.white : Colors.grey.shade400,
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.isSelected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.deepPurpleAccent,
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

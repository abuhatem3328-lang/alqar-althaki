// lib/main.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

void main() {
  // ويدجت أخطاء ودّية بدل الشاشة الحمراء (للتطوير فقط)
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: Colors.black,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'حدث خطأ غير متوقع.\n${details.exceptionAsString()}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ),
      ),
    );
  };

  runApp(const ZekrayatiApp());
}

class ZekrayatiApp extends StatelessWidget {
  const ZekrayatiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF8B5CF6),
      brightness: Brightness.dark,
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: MaterialApp(
        title: 'ذكرياتي',
        debugShowCheckedModeBanner: false,
        // ✅ تفعيل التعريب (يحل No MaterialLocalizations found)
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          colorScheme: scheme,
          useMaterial3: true,
          textTheme: GoogleFonts.cairoTextTheme().apply(
            bodyColor: Colors.white,
            displayColor: Colors.white,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFF191A1F),
            hintStyle: const TextStyle(color: Colors.white60),
            labelStyle: const TextStyle(color: Colors.white70),
            floatingLabelStyle: TextStyle(color: scheme.primary),
            prefixIconColor: Colors.white70,
            suffixIconColor: Colors.white70,
            border: const OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            floatingLabelAlignment: FloatingLabelAlignment.start,
          ),
          textSelectionTheme: TextSelectionThemeData(
            cursorColor: scheme.primary,
            selectionColor: scheme.primary.withOpacity(0.25),
            selectionHandleColor: scheme.primary,
          ),
          appBarTheme: AppBarTheme(
            centerTitle: false,
            backgroundColor: Colors.transparent,
            foregroundColor: scheme.onSurface,
            elevation: 0,
            titleTextStyle: GoogleFonts.cairo(
              fontSize: 20, fontWeight: FontWeight.w800, color: scheme.onSurface,
            ),
          ),
        ),
        routes: {
          '/splash': (_) => const SplashPage(),
          '/home': (_) => const HomeShell(),
        },
        initialRoute: '/splash',
      ),
    );
  }
}

/* ============================ Splash ============================ */

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _ac = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 1100),
  )..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    });
  }

  @override
  void dispose() { _ac.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _MemoriesSplashPainter(cs)),
          // ✅ العنوان في وسط الشاشة تمامًا
          Center(
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.95, end: 1.0)
                  .chain(CurveTween(curve: Curves.easeOutBack)).animate(_ac),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(Icons.collections_bookmark_rounded, size: 96, color: cs.onPrimary.withOpacity(0.95)),
                  const SizedBox(height: 16),
                  Text('ذكرياتي',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(fontSize: 42, fontWeight: FontWeight.w800, color: cs.onPrimary)),
                  const SizedBox(height: 6),
                  Opacity(
                    opacity: 0.85,
                    child: Text('احفظ لحظاتك… وابحث عنها بسهولة',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onPrimary)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// خلفية Splash متجهة؛ استخدام surface لتوافق أوسع.
class _MemoriesSplashPainter extends CustomPainter {
  final ColorScheme cs;
  _MemoriesSplashPainter(this.cs);
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [cs.primary, cs.secondaryContainer, cs.surface],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    final bokeh = Paint()..color = cs.onPrimary.withOpacity(0.06);
    for (final c in [
      Offset(size.width * .2, size.height * .25),
      Offset(size.width * .8, size.height * .2),
      Offset(size.width * .15, size.height * .8),
      Offset(size.width * .75, size.height * .75),
    ]) {
      canvas.drawCircle(c, size.shortestSide * 0.13, bokeh);
    }

    final framePaint = Paint()
      ..color = Colors.white.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    void polaroid(Rect r, double rot) {
      canvas.save();
      canvas.translate(r.center.dx, r.center.dy);
      canvas.rotate(rot);
      canvas.translate(-r.center.dx, -r.center.dy);
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(10));
      canvas.drawRRect(rr, framePaint);
      final bottom = Rect.fromLTWH(r.left, r.bottom - r.height * .25, r.width, r.height * .25);
      canvas.drawRRect(RRect.fromRectAndRadius(bottom, const Radius.circular(10)), framePaint);
      canvas.restore();
    }
    final w = size.width, h = size.height;
    polaroid(Rect.fromCenter(center: Offset(w * .25, h * .6), width: w * .28, height: h * .22), -.18);
    polaroid(Rect.fromCenter(center: Offset(w * .75, h * .55), width: w * .26, height: h * .20), .15);
  }
  @override
  bool shouldRepaint(covariant _MemoriesSplashPainter oldDelegate) => false;
}

/* ============================ Home & Navigation ============================ */

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final MediaIndex _mediaIndex = MediaIndex();

  @override
  void initState() { super.initState(); _mediaIndex.load(); }

  @override
  Widget build(BuildContext context) {
    final pages = [AddPage(index: _mediaIndex), SearchPage(index: _mediaIndex)];
    return Scaffold(
      appBar: AppBar(title: Text(_index == 0 ? 'إضافة ذكرى' : 'بحث في ذكرياتي')),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.add_circle_outlined), selectedIcon: Icon(Icons.add_circle), label: 'إدخال'),
          NavigationDestination(icon: Icon(Icons.search_outlined), selectedIcon: Icon(Icons.search_rounded), label: 'بحث'),
        ],
      ),
    );
  }
}

/* ============================ البيانات والتخزين ============================ */

enum MediaType { image, video }

class MediaItem {
  final String id;
  final String city;
  final String path;
  final MediaType type;
  final DateTime ts;

  MediaItem({required this.id, required this.city, required this.path, required this.type, required this.ts});

  Map<String, dynamic> toJson() => {'id': id, 'city': city, 'path': path, 'type': type.name, 'ts': ts.toIso8601String()};

  static MediaItem fromJson(Map<String, dynamic> j) => MediaItem(
        id: j['id'], city: j['city'], path: j['path'],
        type: (j['type'] == 'video') ? MediaType.video : MediaType.image, ts: DateTime.parse(j['ts']),
      );
}

class MediaIndex extends ChangeNotifier {
  final List<MediaItem> _items = [];
  late Directory _appDir;
  File get _indexFile => File('${_appDir.path}/index.json');

  List<MediaItem> get items => List.unmodifiable(_items);

  Future<Directory> get appDir async {
    _appDir = await getApplicationDocumentsDirectory();
    final mediaDir = Directory('${_appDir.path}/media');
    if (!await mediaDir.exists()) await mediaDir.create(recursive: true);
    return _appDir;
  }

  Future<void> load() async {
    _appDir = await getApplicationDocumentsDirectory();
    if (await _indexFile.exists()) {
      try {
        final raw = await _indexFile.readAsString();
        final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
        _items..clear()..addAll(list.map(MediaItem.fromJson));
        notifyListeners();
      } catch (_) {
        _items.clear();
        await save();
      }
    } else {
      await save();
    }
  }

  Future<void> save() async {
    await _indexFile.writeAsString(jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  Future<List<MediaItem>> addBatch({required String city, required List<File> images, required List<File> videos}) async {
    final slug = _slugify(city);
    final base = Directory('${_appDir.path}/media/$slug');
    if (!await base.exists()) await base.create(recursive: true);

    final added = <MediaItem>[];
    Future<void> copyAll(List<File> srcFiles, MediaType type) async {
      for (final f in srcFiles) {
        final ext = _safeExt(f.path, fallback: type == MediaType.image ? 'jpg' : 'mp4');
        final name = _uniqueName(ext);
        final dest = File('${base.path}/$name');
        await dest.writeAsBytes(await f.readAsBytes());
        final item = MediaItem(id: name, city: city, path: dest.path, type: type, ts: DateTime.now());
        _items.add(item); added.add(item);
      }
    }
    await copyAll(images, MediaType.image);
    await copyAll(videos, MediaType.video);
    await save(); notifyListeners();
    return added;
  }

  Future<int> deleteByIds(List<String> ids) async {
    final set = ids.toSet();
    int removed = 0;
    for (final it in List<MediaItem>.from(_items)) {
      if (set.contains(it.id)) {
        try { final f = File(it.path); if (await f.exists()) { await f.delete(); } } catch (_) {}
        _items.remove(it);
        removed++;
      }
    }
    await save(); notifyListeners();
    return removed;
  }

  List<MediaItem> searchByCity(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return _items.where((e) => e.city.toLowerCase().contains(q)).toList()
      ..sort((a, b) => b.ts.compareTo(a.ts));
  }

  static String _slugify(String s) {
    final lower = s.trim().toLowerCase();
    final replaced = lower.replaceAll(RegExp(r'\s+'), '_');
    return replaced.replaceAll(RegExp(r'[^a-z0-9_\u0600-\u06FF]'), '');
  }

  static String _uniqueName(String ext) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rand = (100000 + math.Random().nextInt(899999)).toString();
    return '${now}_$rand.$ext';
  }

  static String _safeExt(String path, {required String fallback}) {
    final idx = path.lastIndexOf('.');
    if (idx == -1) return fallback;
    final ext = path.substring(idx + 1).toLowerCase();
    return ext.isEmpty ? fallback : ext;
  }
}

/* ============================ صفحة الإدخال ============================ */

class AddPage extends StatefulWidget {
  final MediaIndex index;
  const AddPage({super.key, required this.index});
  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final _formKey = GlobalKey<FormState>();
  final _cityCtrl = TextEditingController();
  final List<File> _pickedImages = [];
  final List<File> _pickedVideos = [];
  bool _busy = false;

  Future<void> _pickImages() async {
    final res = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.image, withData: false);
    if (res == null) return;
    for (final f in res.files) { if (f.path != null) _pickedImages.add(File(f.path!)); }
    setState(() {});
  }

  Future<void> _pickVideos() async {
    final res = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.video, withData: false);
    if (res == null) return;
    for (final f in res.files) { if (f.path != null) _pickedVideos.add(File(f.path!)); }
    setState(() {});
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pickedImages.isEmpty && _pickedVideos.isEmpty) { _toast('أضف صورًا أو فيديوهات أولًا'); return; }
    setState(() => _busy = true);
    try {
      await widget.index.appDir;
      await widget.index.addBatch(city: _cityCtrl.text.trim(), images: _pickedImages, videos: _pickedVideos);
      _pickedImages.clear(); _pickedVideos.clear(); _cityCtrl.clear();
      if (mounted) _toast('تم حفظ الذكرى');
    } catch (e) {
      _toast('فشل الحفظ: $e');
    } finally { if (mounted) setState(() => _busy = false); }
  }

  void _toast(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg, textAlign: TextAlign.right)));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _cityCtrl,
                    textAlign: TextAlign.right,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    decoration: const InputDecoration(
                      labelText: 'المدينة',
                      hintText: 'مثال: الرياض',
                      prefixIcon: Icon(Icons.location_city_rounded),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل اسم المدينة' : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _pickImages,
                          icon: const Icon(Icons.photo_library_rounded),
                          label: const Text('إضافة صور', textAlign: TextAlign.right),
                          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _pickVideos,
                          icon: const Icon(Icons.video_collection_rounded),
                          label: const Text('إضافة فيديوهات', textAlign: TextAlign.right),
                          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _PreviewStrip(images: _pickedImages, videos: _pickedVideos),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('سيتم حفظ الوسائط داخل التطبيق حسب المدينة.',
                        textAlign: TextAlign.right, style: TextStyle(color: cs.onSurfaceVariant)),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16, right: 16, bottom: 16,
            child: FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save_rounded),
              label: Text(_busy ? 'جارٍ الحفظ...' : 'حفظ الذكرى', textAlign: TextAlign.right),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), textStyle: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewStrip extends StatelessWidget {
  final List<File> images;
  final List<File> videos;
  const _PreviewStrip({required this.images, required this.videos});

  @override
  Widget build(BuildContext context) {
    final items = [
      ...images.map((f) => _PreviewItem(path: f.path, type: MediaType.image)),
      ...videos.map((f) => _PreviewItem(path: f.path, type: MediaType.video)),
    ];
    if (items.isEmpty) {
      return Container(
        height: 100, alignment: Alignment.centerRight, padding: const EdgeInsetsDirectional.only(end: 14),
        decoration: BoxDecoration(color: const Color(0xFF191A1F), borderRadius: BorderRadius.circular(12)),
        child: const Text('لا توجد وسائط مضافة بعد', textAlign: TextAlign.right, style: TextStyle(color: Colors.white70)),
      );
    }
    return SizedBox(
      height: 110,
      child: ListView.separated(
        reverse: true, scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (ctx, i) {
          final it = items[i];
          return AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: const Color(0xFF191A1F),
                child: it.type == MediaType.image
                    ? Image.file(File(it.path), fit: BoxFit.cover)
                    : const Center(child: Icon(Icons.play_circle_fill_rounded, size: 44, color: Colors.white70)),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PreviewItem { final String path; final MediaType type; _PreviewItem({required this.path, required this.type}); }

/* ============================ صفحة البحث + التحديد المتعدد ============================ */

class SearchPage extends StatefulWidget {
  final MediaIndex index;
  const SearchPage({super.key, required this.index});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _queryCtrl = TextEditingController();
  List<MediaItem> _results = [];

  bool _selectMode = false;
  final Set<String> _selectedIds = <String>{};

  void _search() => setState(() => _results = widget.index.searchByCity(_queryCtrl.text));

  void _enterSelect(MediaItem item) {
    setState(() {
      _selectMode = true;
      _toggle(item);
    });
  }

  void _toggle(MediaItem item) {
    if (_selectedIds.contains(item.id)) {
      _selectedIds.remove(item.id);
      if (_selectedIds.isEmpty) _selectMode = false;
    } else {
      _selectedIds.add(item.id);
    }
    setState(() {});
  }

  Future<void> _shareSelected() async {
    if (_selectedIds.isEmpty) return;
    final files = _results
        .where((e) => _selectedIds.contains(e.id))
        .map((e) => XFile(e.path, mimeType: _guessMime(e)))
        .toList();
    await Share.shareXFiles(files, text: 'مشاركة من تطبيق ذكرياتي');
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    final count = _selectedIds.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تأكيد الحذف', textAlign: TextAlign.right),
        content: Text('سيتم حذف $count عنصرًا نهائيًا.', textAlign: TextAlign.right),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
        ],
      ),
    );
    if (ok != true) return;
    await widget.index.deleteByIds(_selectedIds.toList());
    _selectedIds.clear();
    _selectMode = false;
    _search();
  }

  String _guessMime(MediaItem e) {
    final p = e.path.toLowerCase();
    if (e.type == MediaType.image) {
      if (p.endsWith('.png')) return 'image/png';
      if (p.endsWith('.webp')) return 'image/webp';
      return 'image/jpeg';
    } else {
      if (p.endsWith('.mov')) return 'video/quicktime';
      if (p.endsWith('.mkv')) return 'video/x-matroska';
      if (p.endsWith('.webm')) return 'video/webm';
      return 'video/mp4';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return WillPopScope(
      onWillPop: () async {
        if (_selectMode) { setState(() { _selectMode = false; _selectedIds.clear(); }); return false; }
        return true;
      },
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _queryCtrl,
                      textAlign: TextAlign.right,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                      decoration: const InputDecoration(
                        hintText: 'ابحث باسم المدينة',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                      onSubmitted: (_) => _search(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _search,
                    icon: const Icon(Icons.manage_search_rounded),
                    label: const Text('ابحث', textAlign: TextAlign.right),
                    style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16)),
                  ),
                ],
              ),
            ),

            if (_selectMode)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D1E23),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'تم تحديد ${_selectedIds.length}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      tooltip: 'مشاركة',
                      onPressed: _shareSelected,
                      icon: const Icon(Icons.share_rounded),
                    ),
                    IconButton(
                      tooltip: 'حذف',
                      onPressed: _deleteSelected,
                      icon: const Icon(Icons.delete_forever_rounded),
                    ),
                    IconButton(
                      tooltip: 'إلغاء التحديد',
                      onPressed: () => setState(() { _selectMode = false; _selectedIds.clear(); }),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),

            Expanded(
              child: _results.isEmpty
                  ? const Padding(
                      padding: EdgeInsetsDirectional.only(end: 16),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text('لا توجد نتائج بعد', textAlign: TextAlign.right, style: TextStyle(color: Colors.white70)),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8,
                        ),
                        itemCount: _results.length,
                        itemBuilder: (ctx, i) {
                          final item = _results[i];
                          final selected = _selectedIds.contains(item.id);
                          return _ResultTile(
                            item: item,
                            selected: selected,
                            onTap: () {
                              if (_selectMode) {
                                _toggle(item);
                              } else {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => ViewerPage(item: item)));
                              }
                            },
                            onLongPress: () => _enterSelect(item),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  final MediaItem item;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  const _ResultTile({required this.item, required this.selected, required this.onTap, required this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              color: const Color(0xFF191A1F),
              child: item.type == MediaType.image
                  ? Image.file(File(item.path), fit: BoxFit.cover)
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        Center(child: Icon(Icons.play_circle_filled_rounded, size: 52, color: cs.primary)),
                      ],
                    ),
            ),
          ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 150),
            opacity: selected ? 1.0 : 0.0,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.primary, width: 3),
                color: cs.primary.withOpacity(0.08),
              ),
            ),
          ),
          PositionedDirectional(
            top: 6, end: 6,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 150),
              scale: selected ? 1.0 : 0.0,
              child: CircleAvatar(
                radius: 14,
                backgroundColor: cs.primary,
                child: const Icon(Icons.check, size: 18, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================ العارض ============================ */

class ViewerPage extends StatefulWidget {
  final MediaItem item;
  const ViewerPage({super.key, required this.item});
  @override
  State<ViewerPage> createState() => _ViewerPageState();
}

class _ViewerPageState extends State<ViewerPage> {
  VideoPlayerController? _vc;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    if (widget.item.type == MediaType.video) {
      _vc = VideoPlayerController.file(File(widget.item.path));
      _vc!.initialize().then((_) { setState(() => _ready = true); _vc!.play(); });
    } else {
      _ready = true;
    }
  }

  @override
  void dispose() { _vc?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isVideo = widget.item.type == MediaType.video;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.item.city} • ${isVideo ? "فيديو" : "صورة"}')),
      body: Padding(
        padding: const EdgeInsetsDirectional.only(end: 12),
        child: Align(
          alignment: Alignment.centerRight,
          child: isVideo
              ? (_ready
                  ? Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        AspectRatio(
                          aspectRatio: _vc!.value.aspectRatio == 0 ? 16 / 9 : _vc!.value.aspectRatio,
                          child: VideoPlayer(_vc!),
                        ),
                        _VideoControls(controller: _vc!),
                      ],
                    )
                  : const CircularProgressIndicator())
              : InteractiveViewer(minScale: 0.5, maxScale: 4, child: Image.file(File(widget.item.path), fit: BoxFit.contain)),
        ),
      ),
      floatingActionButton: isVideo
          ? FloatingActionButton.extended(
              onPressed: () async {
                if (_vc!.value.isPlaying) { await _vc!.pause(); } else { await _vc!.play(); }
                setState(() {});
              },
              icon: Icon(_vc?.value.isPlaying == true ? Icons.pause : Icons.play_arrow),
              label: Text(_vc?.value.isPlaying == true ? 'إيقاف مؤقت' : 'تشغيل'),
              backgroundColor: cs.primary, foregroundColor: cs.onPrimary,
            )
          : null,
    );
  }
}

class _VideoControls extends StatefulWidget {
  final VideoPlayerController controller;
  const _VideoControls({required this.controller});
  @override
  State<_VideoControls> createState() => _VideoControlsState();
}

class _VideoControlsState extends State<_VideoControls> {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      color: Colors.black38,
      child: Row(
        children: [
          IconButton(
            onPressed: () async {
              if (widget.controller.value.isPlaying) { await widget.controller.pause(); } else { await widget.controller.play(); }
              setState(() {});
            },
            icon: Icon(widget.controller.value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white),
          ),
          Expanded(
            child: VideoProgressIndicator(widget.controller, allowScrubbing: true, colors: VideoProgressColors(playedColor: cs.primary)),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

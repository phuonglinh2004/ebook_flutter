import 'package:flutter/material.dart';

import 'pages/reader_page.dart';
import 'pages/toc_page.dart';
import 'pages/setting_page.dart';
import 'services/settings_service.dart';

void main() {
  runApp(const EbookApp());
}

class EbookApp extends StatefulWidget {
  const EbookApp({super.key});

  @override
  State<EbookApp> createState() => _EbookAppState();
}

class _EbookAppState extends State<EbookApp> {
  final SettingsService _settings = SettingsService();

  // ✅ Danh sách sách (thêm / đổi tên tùy ý)
  final List<Map<String, String>> _books = [
    {
      'title': 'Hành trình bình minh',
      'path': 'assets/books/book_1.txt',
    },
    {
      'title': 'Tình yêu của tôi',
      'path': 'assets/books/book_2.txt',
    },
  ];

  int _selectedBookIndex = 0; // sách đang chọn

  bool _isDarkMode = false;
  double _fontSize = 18;
  int _lastPage = 0;
  int _pageCount = 0;
  int _bottomIndex = 0;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _initSettings();
  }

  Future<void> _initSettings() async {
    await _settings.load();
    setState(() {
      _isDarkMode = _settings.isDarkMode;
      _fontSize = _settings.fontSize;
      _lastPage = _settings.lastPage;
      _loaded = true;
    });
  }

  ThemeData _buildTheme(Brightness brightness) {
    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      colorSchemeSeed: Colors.deepPurple,
    );
    return base.copyWith(
      scaffoldBackgroundColor:
          brightness == Brightness.dark ? const Color(0xFF121212) : const Color(0xFFF7F3E9),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sách điện tử',
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        appBar: AppBar(
          title: Text(
            'Sách điện tử - ${_books[_selectedBookIndex]['title']} - Trang ${_lastPage + 1}/$_pageCount',
          ),
          centerTitle: true,
          actions: [
            // ✅ Menu chọn sách
            PopupMenuButton<int>(
              tooltip: 'Chọn sách',
              icon: const Icon(Icons.menu_book_outlined),
              onSelected: (index) {
                setState(() {
                  _selectedBookIndex = index;
                  _lastPage = 0;
                  _pageCount = 0;
                  _bottomIndex = 0;
                });
                // nếu muốn lưu luôn sách đang chọn thì có thể thêm vào SettingsService
              },
              itemBuilder: (context) => List.generate(_books.length, (index) {
                return PopupMenuItem(
                  value: index,
                  child: Text(_books[index]['title']!),
                );
              }),
            ),
            // ✅ Nút dark / light
            IconButton(
              tooltip: _isDarkMode ? 'Chế độ sáng' : 'Chế độ tối',
              onPressed: () {
                setState(() => _isDarkMode = !_isDarkMode);
                _settings.save(isDarkMode: _isDarkMode);
              },
              icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
            ),
          ],
        ),
        body: _buildBody(),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _bottomIndex,
          onTap: (i) => setState(() => _bottomIndex = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Đọc sách'),
            BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Mục lục'),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Cài đặt'),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_bottomIndex) {
      case 1:
        return TocPage(
          pageCount: _pageCount,
          currentPage: _lastPage,
          onJumpToPage: (index) {
            setState(() {
              _lastPage = index;
              _bottomIndex = 0;
            });
            _settings.save(lastPage: _lastPage);
          },
        );
      case 2:
        return SettingsPage(
          fontSize: _fontSize,
          isDarkMode: _isDarkMode,
          onChanged: (font, dark) {
            setState(() {
              _fontSize = font;
              _isDarkMode = dark;
            });
            _settings.save(fontSize: _fontSize, isDarkMode: _isDarkMode);
          },
        );
      default:
        return ReaderPage(
          fontSize: _fontSize,
          isDarkMode: _isDarkMode,
          initialPage: _lastPage,
          onPageChanged: (index) {
            setState(() => _lastPage = index);
            _settings.save(lastPage: _lastPage);
          },
          onPageCount: (count) {
            if (_pageCount != count) {
              setState(() => _pageCount = count);
            }
          },
          // ✅ truyền đúng đường dẫn sách đang chọn
          bookAssetPath: _books[_selectedBookIndex]['path']!,
        );
    }
  }
}

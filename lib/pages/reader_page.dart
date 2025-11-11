// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart' show rootBundle;
// import '../widgets/book_page_painter.dart';

// class ReaderPage extends StatefulWidget {
//   final double fontSize;
//   final bool isDarkMode;
//   final int initialPage;
//   final ValueChanged<int> onPageChanged;
//   final ValueChanged<int> onPageCount;
//   final String bookAssetPath; 

//   const ReaderPage({
//     super.key,
//     required this.fontSize,
//     required this.isDarkMode,
//     required this.initialPage,
//     required this.onPageChanged,
//     required this.onPageCount,
//     required this.bookAssetPath, 
//   });


//   @override
//   State<ReaderPage> createState() => _ReaderPageState();
// }

// class _ReaderPageState extends State<ReaderPage> {
//   late PageController _controller;
//   List<String> _pages = [];
//   bool _loading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadBook();
//   }

//   Future<void> _loadBook() async {
//     final raw = await rootBundle.loadString(widget.bookAssetPath);

//     // 👉 TÁCH THEO CHƯƠNG THAY VÌ THEO SỐ KÝ TỰ
//     _pages = _splitByChapter(raw);

//     // Nếu không tìm được chương nào, fallback chia thô cho chắc
//     if (_pages.isEmpty) {
//       _pages = _splitByLength(raw);
//     }

//     final initial = (widget.initialPage < _pages.length)
//         ? widget.initialPage
//         : 0;

//     _controller = PageController(initialPage: initial);

//     widget.onPageCount(_pages.length);
//     widget.onPageChanged(initial);

//     setState(() {
//       _loading = false;
//     });
//   }

//   /// Tách nội dung dựa vào dòng bắt đầu bằng "Chương"
//   List<String> _splitByChapter(String text) {
//     final lines = text.split('\n');
//     final chapters = <String>[];
//     String current = '';

//     for (final rawLine in lines) {
//       final line = rawLine.trimRight();

//       // Nếu gặp tiêu đề chương mới
//       if (line.toLowerCase().startsWith('chương')) {
//         if (current.trim().isNotEmpty) {
//           chapters.add(current.trim());
//         }
//         current = line + '\n'; // bắt đầu chương mới
//       } else {
//         current += rawLine + '\n';
//       }
//     }

//     if (current.trim().isNotEmpty) {
//       chapters.add(current.trim());
//     }

//     return chapters;
//   }

//   /// Fallback: cắt theo độ dài nếu file không có từ "Chương"
//   List<String> _splitByLength(String text, {int perPage = 900}) {
//     text = text.replaceAll('\r\n', '\n');
//     final result = <String>[];
//     for (int i = 0; i < text.length; i += perPage) {
//       final end = (i + perPage > text.length) ? text.length : i + perPage;
//       result.add(text.substring(i, end).trim());
//     }
//     return result.isEmpty ? ['Không có nội dung sách.'] : result;
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_loading) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     return PageView.builder(
//       controller: _controller,
//       itemCount: _pages.length,
//       onPageChanged: widget.onPageChanged,
//       itemBuilder: (context, index) {
//         return Padding(
//           padding: const EdgeInsets.all(16),
//           child: CustomPaint(
//             painter: BookPagePainter(
//               text: _pages[index],
//               fontSize: widget.fontSize,
//               isDarkMode: widget.isDarkMode,
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../widgets/book_page_painter.dart';

class ReaderPage extends StatefulWidget {
  final double fontSize;
  final bool isDarkMode;
  final int initialPage;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPageCount;
  final String bookAssetPath; // đường dẫn asset của sách

  const ReaderPage({
    super.key,
    required this.fontSize,
    required this.isDarkMode,
    required this.initialPage,
    required this.onPageChanged,
    required this.onPageCount,
    required this.bookAssetPath,
  });

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  PageController? _controller;
  List<String> _pages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBook();
  }

  // Khi đổi sách (bookAssetPath) từ main.dart, reload nội dung
  @override
  void didUpdateWidget(covariant ReaderPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    // đổi sách
    if (oldWidget.bookAssetPath != widget.bookAssetPath ||
        oldWidget.initialPage != widget.initialPage) {
      _loadBook();
      return;
    }

    // đổi font / theme chỉ cần vẽ lại
    if (oldWidget.fontSize != widget.fontSize ||
        oldWidget.isDarkMode != widget.isDarkMode) {
      setState(() {});
    }
  }

  Future<void> _loadBook() async {
    setState(() {
      _loading = true;
    });

    final raw = await rootBundle.loadString(widget.bookAssetPath);

    // 1) thử tách theo chương
    _pages = _splitByChapter(raw);

    // 2) nếu không tìm thấy chương, fallback cắt theo độ dài
    if (_pages.isEmpty) {
      _pages = _splitByLength(raw);
    }

    final initial = (widget.initialPage < _pages.length)
        ? widget.initialPage
        : 0;

    _controller?.dispose();
    _controller = PageController(initialPage: initial);

    widget.onPageCount(_pages.length);
    widget.onPageChanged(initial);

    setState(() {
      _loading = false;
    });
  }

  /// Tách nội dung dựa vào dòng bắt đầu bằng "Chương"
  List<String> _splitByChapter(String text) {
    final lines = text.split('\n');
    final chapters = <String>[];
    String current = '';

    for (final rawLine in lines) {
      final line = rawLine.trimRight();

      if (line.toLowerCase().startsWith('chương')) {
        // gặp chương mới -> lưu chương cũ
        if (current.trim().isNotEmpty) {
          chapters.add(current.trim());
        }
        current = line + '\n'; // bắt đầu chương mới
      } else {
        current += rawLine + '\n';
      }
    }

    if (current.trim().isNotEmpty) {
      chapters.add(current.trim());
    }

    return chapters;
  }

  /// Fallback: cắt theo độ dài nếu file không có "Chương"
  List<String> _splitByLength(String text, {int perPage = 900}) {
    text = text.replaceAll('\r\n', '\n');
    final result = <String>[];
    for (int i = 0; i < text.length; i += perPage) {
      final end = (i + perPage > text.length) ? text.length : i + perPage;
      result.add(text.substring(i, end).trim());
    }
    return result.isEmpty ? ['Không có nội dung sách.'] : result;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return PageView.builder(
      controller: _controller,
      itemCount: _pages.length,
      onPageChanged: widget.onPageChanged,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: CustomPaint(
            painter: BookPagePainter(
              text: _pages[index],
              fontSize: widget.fontSize,
              isDarkMode: widget.isDarkMode,
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}

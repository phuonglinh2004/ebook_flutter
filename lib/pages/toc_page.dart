import 'package:flutter/material.dart';

class TocPage extends StatelessWidget {
  final int pageCount;
  final int currentPage;
  final ValueChanged<int> onJumpToPage;

  const TocPage({
    super.key,
    required this.pageCount,
    required this.currentPage,
    required this.onJumpToPage,
  });

  @override
  Widget build(BuildContext context) {
    if (pageCount == 0) {
      return const Center(child: Text('Chưa có dữ liệu mục lục.'));
    }
    return ListView.builder(
      itemCount: pageCount,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text('Trang ${index + 1}'),
          trailing: index == currentPage
              ? const Icon(Icons.bookmark, color: Colors.deepPurple)
              : null,
          onTap: () => onJumpToPage(index),
        );
      },
    );
  }
}

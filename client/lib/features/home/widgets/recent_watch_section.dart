import 'package:flutter/material.dart';
import 'section_header.dart';
import 'media_card.dart';

/// 最近观看区域
class RecentWatchSection extends StatelessWidget {
  const RecentWatchSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '最近观看',
          count: 25,
          onMoreTap: () {
            Navigator.pushNamed(context, '/watch-history');
          },
        ),
        const SizedBox(height: 16),
        _buildMediaList(context),
      ],
    );
  }

  Widget _buildMediaList(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;
    final crossAxisCount = isWideScreen ? 5 : 3;

    // TODO: 从 Provider 获取数据
    final recentItems = List.generate(
      crossAxisCount,
      (index) => _MockMedia(
        id: 'recent_$index',
        title: index == 0
            ? '名侦探柯南：绯色的子弹'
            : index == 1
                ? '哪吒之魔童降世'
                : '电影 ${index + 1}',
        posterUrl: '',
        progress: 0.3 + (index * 0.1),
        duration: 5026,
      ),
    );

    return SizedBox(
      height: isWideScreen ? 240 : 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: recentItems.length,
        itemBuilder: (context, index) {
          final item = recentItems[index];
          return Padding(
            padding: EdgeInsets.only(
              right: isWideScreen ? 16 : 12,
            ),
            child: MediaCard(
              width: isWideScreen ? 160 : 120,
              title: item.title,
              posterUrl: item.posterUrl,
              progress: item.progress,
              duration: item.duration,
              onTap: () {
                // TODO: 跳转到详情页
              },
            ),
          );
        },
      ),
    );
  }
}

class _MockMedia {
  final String id;
  final String title;
  final String posterUrl;
  final double progress;
  final int duration;

  _MockMedia({
    required this.id,
    required this.title,
    required this.posterUrl,
    required this.progress,
    required this.duration,
  });
}

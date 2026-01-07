import 'package:flutter/material.dart';
import 'section_header.dart';
import 'media_card.dart';

/// 电视剧区域
class TvShowSection extends StatelessWidget {
  const TvShowSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '电视剧',
          count: 89,
          onMoreTap: () {
            Navigator.pushNamed(context, '/tv-shows');
          },
        ),
        const SizedBox(height: 16),
        _buildTvShowGrid(context),
      ],
    );
  }

  Widget _buildTvShowGrid(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;
    final crossAxisCount = isWideScreen ? 6 : 3;

    // TODO: 从 Provider 获取数据
    final tvShows = List.generate(
      crossAxisCount,
      (index) => _MockTvShow(
        id: 'tv_$index',
        title: index == 0
            ? '老友记 第十季'
            : index == 1
                ? '绝命毒师'
                : '电视剧 ${index + 1}',
        posterUrl: '',
        rating: 8.4 + (index * 0.2),
      ),
    );

    return SizedBox(
      height: isWideScreen ? 280 : 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tvShows.length,
        itemBuilder: (context, index) {
          final show = tvShows[index];
          return Padding(
            padding: EdgeInsets.only(
              right: isWideScreen ? 16 : 12,
            ),
            child: MediaCard(
              width: isWideScreen ? 160 : 110,
              title: show.title,
              posterUrl: show.posterUrl,
              rating: show.rating,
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

class _MockTvShow {
  final String id;
  final String title;
  final String posterUrl;
  final double rating;

  _MockTvShow({
    required this.id,
    required this.title,
    required this.posterUrl,
    required this.rating,
  });
}

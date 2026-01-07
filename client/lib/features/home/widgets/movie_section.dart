import 'package:flutter/material.dart';
import 'section_header.dart';
import 'media_card.dart';

/// 电影区域
class MovieSection extends StatelessWidget {
  const MovieSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '电影',
          count: 4450,
          onMoreTap: () {
            Navigator.pushNamed(context, '/movies');
          },
        ),
        const SizedBox(height: 16),
        _buildMovieGrid(context),
      ],
    );
  }

  Widget _buildMovieGrid(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;
    final crossAxisCount = isWideScreen ? 6 : 3;

    // TODO: 从 Provider 获取数据
    final movies = List.generate(
      crossAxisCount,
      (index) => _MockMovie(
        id: 'movie_$index',
        title: index == 0
            ? '坏蛋联盟 2'
            : index == 1
                ? '哆啦A梦：大雄的地球交响乐'
                : index == 2
                    ? '名侦探柯南：百万美元的五棱星'
                    : '电影 ${index + 1}',
        posterUrl: '',
        rating: 7.6 + (index * 0.3),
      ),
    );

    return SizedBox(
      height: isWideScreen ? 280 : 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return Padding(
            padding: EdgeInsets.only(
              right: isWideScreen ? 16 : 12,
            ),
            child: MediaCard(
              width: isWideScreen ? 160 : 110,
              title: movie.title,
              posterUrl: movie.posterUrl,
              rating: movie.rating,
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

class _MockMovie {
  final String id;
  final String title;
  final String posterUrl;
  final double rating;

  _MockMovie({
    required this.id,
    required this.title,
    required this.posterUrl,
    required this.rating,
  });
}

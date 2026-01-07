import 'package:flutter/material.dart';
import 'section_header.dart';

/// 合集类型
enum CollectionType {
  movie,
  tvShow,
}

/// 合集区域（电影合集/电视剧合集）
class CollectionSection extends StatelessWidget {
  final CollectionType type;

  const CollectionSection({
    super.key,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final title = type == CollectionType.movie ? '电影合集' : '电视剧合集';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: title,
          onMoreTap: () {
            Navigator.pushNamed(
              context,
              type == CollectionType.movie
                  ? '/movie-collections'
                  : '/tv-collections',
            );
          },
        ),
        const SizedBox(height: 16),
        _buildCollectionList(context),
      ],
    );
  }

  Widget _buildCollectionList(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;

    // TODO: 从 Provider 获取数据
    final collections = List.generate(
      3,
      (index) => _MockCollection(
        id: 'collection_$index',
        name: type == CollectionType.movie
            ? '漫威电影宇宙'
            : '权力的游戏系列',
        count: 30 + index * 5,
        coverUrl: '',
      ),
    );

    return SizedBox(
      height: isWideScreen ? 120 : 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: collections.length,
        itemBuilder: (context, index) {
          final collection = collections[index];
          return Padding(
            padding: EdgeInsets.only(
              right: isWideScreen ? 16 : 12,
            ),
            child: _buildCollectionCard(
              context,
              collection,
              isWideScreen,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCollectionCard(
    BuildContext context,
    _MockCollection collection,
    bool isWideScreen,
  ) {
    return GestureDetector(
      onTap: () {
        // TODO: 跳转到合集详情
      },
      child: Container(
        width: isWideScreen ? 300 : 250,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // 封面
            Container(
              width: isWideScreen ? 80 : 60,
              height: isWideScreen ? 80 : 60,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.collections,
                size: isWideScreen ? 40 : 30,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(width: 16),

            // 信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    collection.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${collection.count} 部',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MockCollection {
  final String id;
  final String name;
  final int count;
  final String coverUrl;

  _MockCollection({
    required this.id,
    required this.name,
    required this.count,
    required this.coverUrl,
  });
}

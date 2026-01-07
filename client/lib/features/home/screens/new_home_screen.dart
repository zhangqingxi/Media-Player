import 'package:flutter/material.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/recent_watch_section.dart';
import '../widgets/movie_section.dart';
import '../widgets/tv_show_section.dart';
import '../widgets/collection_section.dart';
import '../widgets/unmatched_section.dart';

/// 首页 - 仿网易爆米花
/// 支持响应式布局（PC/H5）
class NewHomeScreen extends StatefulWidget {
  const NewHomeScreen({super.key});

  @override
  State<NewHomeScreen> createState() => _NewHomeScreenState();
}

class _NewHomeScreenState extends State<NewHomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // 顶部导航栏
          const HomeAppBar(),

          // 内容区域
          SliverToBoxAdapter(
            child: _buildContent(context),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;

    return Container(
      constraints: BoxConstraints(
        maxWidth: isWideScreen ? 1200 : double.infinity,
      ),
      margin: EdgeInsets.symmetric(
        horizontal: isWideScreen ? 24 : 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),

          // 1. 最近观看
          const RecentWatchSection(),
          const SizedBox(height: 32),

          // 2. 电影
          const MovieSection(),
          const SizedBox(height: 32),

          // 3. 电视剧
          const TvShowSection(),
          const SizedBox(height: 32),

          // 4. 电影合集
          const CollectionSection(type: CollectionType.movie),
          const SizedBox(height: 32),

          // 5. 电视剧合集
          const CollectionSection(type: CollectionType.tvShow),
          const SizedBox(height: 32),

          // 6. 未匹配
          const UnmatchedSection(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

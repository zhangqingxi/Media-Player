import 'package:flutter/material.dart';

/// 首页顶部导航栏
class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;

    return SliverAppBar(
      floating: true,
      snap: true,
      elevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      title: Row(
        children: [
          // Logo
          Image.asset(
            'assets/images/logo.png',
            height: 32,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.movie, size: 32);
            },
          ),
          const SizedBox(width: 8),
          if (isWideScreen)
            const Text(
              '网易爆米花',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
      actions: [
        // 搜索
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            Navigator.pushNamed(context, '/search');
          },
        ),

        // 菜单（移动端）
        if (!isWideScreen)
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openEndDrawer();
            },
          ),

        // 刷新
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () {
            // TODO: 刷新数据
          },
        ),

        const SizedBox(width: 8),
      ],
    );
  }
}

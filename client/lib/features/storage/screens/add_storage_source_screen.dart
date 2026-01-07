import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/network/dio_client.dart';
import '../providers/storage_source_provider.dart';
import 'local_storage_config_screen.dart';
import 'webdav_config_screen.dart';
import 'smb_config_screen.dart';
import 'cloud115_auth_screen.dart';

class AddStorageSourceScreen extends ConsumerWidget {
  const AddStorageSourceScreen({super.key});

  /// 处理115授权：点击时直接请求服务器获取URL并跳转
  Future<void> _handle115Auth(BuildContext context, WidgetRef ref) async {
    // 显示loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final dio = ref.read(dioClientProvider);
      final response = await dio.post('/cloud115/auth');

      final authUrl = response.data['auth_url'] as String?;
      if (authUrl == null) {
        throw Exception('未获取到授权链接');
      }

      // 关闭loading
      if (context.mounted) Navigator.pop(context);

      // 直接在浏览器中打开授权页面
      final uri = Uri.parse(authUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);

        if (context.mounted) {
          // 显示提示并跳转到115授权状态页面
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('请在浏览器中完成授权'),
              duration: Duration(seconds: 3),
            ),
          );

          // 跳转到115授权状态页面
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const Cloud115AuthScreen(),
            ),
          );
        }
      } else {
        throw Exception('无法打开授权链接');
      }
    } catch (e) {
      // 关闭loading
      if (context.mounted) Navigator.pop(context);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('授权失败: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('添加新文件源'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 本地存储
          _buildSectionHeader('本地存储'),
          _buildStorageTypeCard(
            context,
            icon: Icons.folder,
            iconColor: const Color(0xFF4A90E2),
            title: '本地目录',
            subtitle: '扫描本地文件夹',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LocalStorageConfigScreen(),
                ),
              );
            },
          ),
          
          const SizedBox(height: 24),
          
          // 网络存储
          _buildSectionHeader('网络存储'),
          _buildStorageTypeCard(
            context,
            icon: Icons.cloud,
            iconColor: const Color(0xFF5B9BD5),
            title: 'WebDAV',
            subtitle: '连接 WebDAV 服务器',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WebDAVConfigScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildStorageTypeCard(
            context,
            icon: Icons.share,
            iconColor: const Color(0xFF70AD47),
            title: 'SMB',
            subtitle: '连接 SMB/CIFS 共享',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SMBConfigScreen(),
                ),
              );
            },
          ),
          
          const SizedBox(height: 24),
          
          // 云盘存储
          _buildSectionHeader('云盘存储'),
          _buildStorageTypeCard(
            context,
            icon: Icons.cloud_queue,
            iconColor: const Color(0xFF0066FF),
            title: '115网盘',
            subtitle: '连接 115 云存储',
            badge: '需授权',
            badgeColor: Colors.orange,
            onTap: () => _handle115Auth(context, ref),
          ),
          const SizedBox(height: 12),
          _buildStorageTypeCard(
            context,
            icon: Icons.cloud_off,
            iconColor: Colors.grey,
            title: '阿里云盘',
            subtitle: '连接阿里云盘',
            badge: '待接入',
            badgeColor: Colors.grey,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('阿里云盘功能待接入')),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildStorageTypeCard(
            context,
            icon: Icons.cloud_off,
            iconColor: Colors.grey,
            title: '百度网盘',
            subtitle: '连接百度网盘',
            badge: '待接入',
            badgeColor: Colors.grey,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('百度网盘功能待接入')),
              );
            },
          ),
          
          const SizedBox(height: 24),
          
          // 媒体服务器
          _buildSectionHeader('媒体服务器'),
          _buildStorageTypeCard(
            context,
            icon: Icons.video_library,
            iconColor: Colors.grey,
            title: 'Emby',
            subtitle: '连接 Emby 服务器',
            badge: '待接入',
            badgeColor: Colors.grey,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Emby 功能待接入')),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildStorageTypeCard(
            context,
            icon: Icons.video_library,
            iconColor: Colors.grey,
            title: 'Jellyfin',
            subtitle: '连接 Jellyfin 服务器',
            badge: '待接入',
            badgeColor: Colors.grey,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Jellyfin 功能待接入')),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildStorageTypeCard(
            context,
            icon: Icons.video_library,
            iconColor: Colors.grey,
            title: 'Plex',
            subtitle: '连接 Plex 服务器',
            badge: '待接入',
            badgeColor: Colors.grey,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Plex 功能待接入')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          color: Colors.grey,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildStorageTypeCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    String? badge,
    Color? badgeColor,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Colors.grey.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // 图标
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              // 标题和副标题
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor?.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: badgeColor ?? Colors.grey,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              badge,
                              style: TextStyle(
                                fontSize: 11,
                                color: badgeColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              // 箭头
              Icon(
                Icons.chevron_right,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

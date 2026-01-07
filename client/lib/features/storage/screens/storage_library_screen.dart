import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/storage_source_provider.dart';

/// 资源库主页面（一级页面，带底部导航）
class StorageLibraryScreen extends ConsumerWidget {
  const StorageLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storageSources = ref.watch(storageSourceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('资源库'),
        actions: [
          // 扫描按钮
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () {
              // TODO: 触发扫描
            },
          ),
          // 添加存储源按钮
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.pushNamed(context, '/storage/add');
            },
          ),
        ],
      ),
      body: storageSources.when(
        data: (sources) {
          if (sources.isEmpty) {
            return _buildEmptyState(context);
          }

          // 按类型分组
          final localSources = sources.where((s) => s.storageType == 'local').toList();
          final cloud115Sources = sources.where((s) => s.storageType == 'cloud115').toList();
          final webdavSources = sources.where((s) => s.storageType == 'webdav').toList();
          final smbSources = sources.where((s) => s.storageType == 'smb').toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 本地下载
              if (localSources.isNotEmpty) ...[
                _buildSourceCard(
                  context,
                  icon: Icons.folder,
                  iconColor: Colors.blue,
                  title: '本地下载',
                  sources: localSources,
                ),
                const SizedBox(height: 16),
              ],

              // 115网盘
              if (cloud115Sources.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(
                    '115网盘',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                ...cloud115Sources.map((source) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildSourceCard(
                        context,
                        icon: Icons.cloud,
                        iconColor: Colors.blue,
                        title: source.name,
                        sources: [source],
                        showMenu: true,
                      ),
                    )),
                const SizedBox(height: 16),
              ],

              // WebDAV
              if (webdavSources.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(
                    'WebDAV',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                ...webdavSources.map((source) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildSourceCard(
                        context,
                        icon: Icons.cloud_outlined,
                        iconColor: Colors.orange,
                        title: source.name,
                        sources: [source],
                        showMenu: true,
                      ),
                    )),
              ],

              // SMB
              if (smbSources.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(
                    'SMB',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                ...smbSources.map((source) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildSourceCard(
                        context,
                        icon: Icons.storage,
                        iconColor: Colors.green,
                        title: source.name,
                        sources: [source],
                        showMenu: true,
                      ),
                    )),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('加载失败: $error'),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.storage_outlined,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            '还没有存储源',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '添加存储源并扫描文件来开始',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/storage/add');
            },
            icon: const Icon(Icons.add),
            label: const Text('添加存储源'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSourceCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required List sources,
    bool showMenu = false,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (sources.isNotEmpty) {
            Navigator.pushNamed(
              context,
              '/storage/browse',
              arguments: sources.first.id,
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (showMenu)
                IconButton(
                  icon: const Icon(Icons.more_horiz),
                  onPressed: () {
                    _showSourceMenu(context, sources.first);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSourceMenu(BuildContext context, dynamic source) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('编辑'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 编辑存储源
              },
            ),
            ListTile(
              leading: const Icon(Icons.sync),
              title: const Text('扫描'),
              onTap: () {
                Navigator.pop(context);
                // TODO: 扫描存储源
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('删除', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                // TODO: 删除存储源
              },
            ),
          ],
        ),
      ),
    );
  }
}

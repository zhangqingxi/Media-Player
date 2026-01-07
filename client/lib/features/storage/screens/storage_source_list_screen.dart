import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/storage_source_provider.dart';
import 'add_storage_source_screen.dart';
import 'scan_path_management_screen.dart';

class StorageSourceListScreen extends ConsumerWidget {
  const StorageSourceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storageSourcesAsync = ref.watch(storageSourceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('存储源管理'),
      ),
      body: storageSourcesAsync.when(
        data: (sources) {
          if (sources.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.storage_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '还没有存储源',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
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
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(storageSourceProvider);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sources.length,
              itemBuilder: (context, index) {
                final source = sources[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      child: Icon(
                        _getStorageIcon(source.storageType),
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    title: Text(source.name),
                    subtitle: Text(source.displayType),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'manage',
                          child: Row(
                            children: [
                              Icon(Icons.folder_open, size: 20),
                              SizedBox(width: 8),
                              Text('管理目录'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'scan',
                          child: Row(
                            children: [
                              Icon(Icons.refresh, size: 20),
                              SizedBox(width: 8),
                              Text('扫描'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 20, color: Colors.red),
                              SizedBox(width: 8),
                              Text('删除', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) async {
                        if (value == 'manage') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ScanPathManagementScreen(
                                storageSource: source,
                              ),
                            ),
                          );
                        } else if (value == 'delete') {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('确认删除'),
                              content: Text('确定要删除存储源 "${source.name}" 吗？'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('取消'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('删除', style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true && context.mounted) {
                            try {
                              await ref.read(storageSourceProvider.notifier).deleteStorageSource(source.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('存储源已删除')),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('删除失败: $e')),
                                );
                              }
                            }
                          }
                        } else if (value == 'scan') {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('扫描功能即将推出')),
                          );
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('加载失败: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(storageSourceProvider),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddStorageSourceScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('添加存储源'),
      ),
    );
  }

  IconData _getStorageIcon(String type) {
    switch (type) {
      case 'local':
        return Icons.folder;
      case 'webdav':
        return Icons.cloud;
      case 'smb':
        return Icons.share;
      case '115':
        return Icons.cloud_queue;
      default:
        return Icons.storage;
    }
  }
}

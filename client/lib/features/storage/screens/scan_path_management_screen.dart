import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/storage_source.dart';
import '../providers/scan_path_provider.dart';
import 'file_browser_screen.dart';

class ScanPathManagementScreen extends ConsumerWidget {
  final StorageSource storageSource;

  const ScanPathManagementScreen({
    super.key,
    required this.storageSource,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scanPathsAsync = ref.watch(scanPathProvider(storageSource.id));

    return Scaffold(
      appBar: AppBar(
        title: Text('${storageSource.name} - 目录管理'),
      ),
      body: scanPathsAsync.when(
        data: (scanPaths) {
          if (scanPaths.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.folder_open,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '还没有扫描路径',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '点击下方按钮添加要扫描的目录',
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
              ref.invalidate(scanPathProvider(storageSource.id));
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: scanPaths.length,
              itemBuilder: (context, index) {
                final scanPath = scanPaths[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: scanPath.isActive,
                        onChanged: (value) async {
                          try {
                            await ref
                                .read(scanPathProvider(storageSource.id).notifier)
                                .toggleActive(scanPath.id, value);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(value ? '已启用扫描' : '已禁用扫描'),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('操作失败: $e')),
                              );
                            }
                          }
                        },
                        title: Text(
                          scanPath.path,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: scanPath.isActive ? null : Colors.grey,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('电影数量: ${scanPath.movieCount}'),
                            if (scanPath.lastScanAt != null)
                              Text(
                                '最后扫描: ${_formatDateTime(scanPath.lastScanAt!)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                          ],
                        ),
                        secondary: Icon(
                          Icons.folder,
                          color: scanPath.isActive
                              ? Theme.of(context).primaryColor
                              : Colors.grey,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('扫描功能即将推出')),
                                );
                              },
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('扫描'),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('确认删除'),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('确定要删除扫描路径吗？'),
                                        const SizedBox(height: 8),
                                        Text(
                                          scanPath.path,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '该路径下的 ${scanPath.movieCount} 部电影将被移除',
                                          style: TextStyle(
                                            color: Colors.red[700],
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text('取消'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        child: const Text(
                                          '删除',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirm == true && context.mounted) {
                                  try {
                                    final deletedCount = await ref
                                        .read(scanPathProvider(storageSource.id).notifier)
                                        .deleteScanPath(scanPath.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('已删除，移除了 $deletedCount 部电影'),
                                        ),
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
                              },
                              icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                              label: const Text(
                                '删除',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                onPressed: () => ref.invalidate(scanPathProvider(storageSource.id)),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push<String>(
            context,
            MaterialPageRoute(
              builder: (context) => FileBrowserScreen(
                storageSource: storageSource,
              ),
            ),
          );

          if (result != null && context.mounted) {
            try {
              await ref
                  .read(scanPathProvider(storageSource.id).notifier)
                  .addScanPath(result);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('扫描路径已添加')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('添加失败: $e')),
                );
              }
            }
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('添加目录'),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) return '刚刚';
    if (difference.inHours < 1) return '${difference.inMinutes} 分钟前';
    if (difference.inDays < 1) return '${difference.inHours} 小时前';
    if (difference.inDays < 7) return '${difference.inDays} 天前';

    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
  }
}

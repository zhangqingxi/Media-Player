import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../models/storage_source.dart';
import '../models/file_item.dart';

final fileBrowserProvider = StateNotifierProvider.family<FileBrowserNotifier, AsyncValue<List<FileItem>>, FileBrowserParams>(
  (ref, params) {
    return FileBrowserNotifier(ref.read(dioClientProvider), params);
  },
);

class FileBrowserParams {
  final String storageSourceId;
  final String? path;

  FileBrowserParams(this.storageSourceId, [this.path]);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FileBrowserParams &&
          runtimeType == other.runtimeType &&
          storageSourceId == other.storageSourceId &&
          path == other.path;

  @override
  int get hashCode => storageSourceId.hashCode ^ path.hashCode;
}

class FileBrowserNotifier extends StateNotifier<AsyncValue<List<FileItem>>> {
  final Dio dio;
  final FileBrowserParams params;

  FileBrowserNotifier(this.dio, this.params) : super(const AsyncValue.loading()) {
    loadFiles();
  }

  Future<void> loadFiles() async {
    state = const AsyncValue.loading();
    try {
      final response = await dio.get(
        '/storage-sources/${params.storageSourceId}/files',
        queryParameters: params.path != null ? {'path': params.path} : null,
      );
      
      final items = response.data['items'] as List? ?? [];
      final files = items.map((json) => FileItem.fromJson(json)).toList();
      
      // 目录排在前面
      files.sort((a, b) {
        if (a.isDirectory && !b.isDirectory) return -1;
        if (!a.isDirectory && b.isDirectory) return 1;
        return a.name.compareTo(b.name);
      });
      
      state = AsyncValue.data(files);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

class FileBrowserScreen extends ConsumerStatefulWidget {
  final StorageSource storageSource;
  final String? initialPath;

  const FileBrowserScreen({
    super.key,
    required this.storageSource,
    this.initialPath,
  });

  @override
  ConsumerState<FileBrowserScreen> createState() => _FileBrowserScreenState();
}

class _FileBrowserScreenState extends ConsumerState<FileBrowserScreen> {
  String? currentPath;
  final List<String> pathHistory = [];

  @override
  void initState() {
    super.initState();
    currentPath = widget.initialPath;
  }

  void navigateToPath(String path) {
    if (currentPath != null) {
      pathHistory.add(currentPath!);
    }
    setState(() {
      currentPath = path;
    });
  }

  void navigateBack() {
    if (pathHistory.isNotEmpty) {
      setState(() {
        currentPath = pathHistory.removeLast();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final params = FileBrowserParams(widget.storageSource.id, currentPath);
    final filesAsync = ref.watch(fileBrowserProvider(params));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('选择目录'),
            if (currentPath != null)
              Text(
                currentPath!,
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        leading: pathHistory.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: navigateBack,
              )
            : null,
        actions: [
          if (currentPath != null)
            TextButton(
              onPressed: () {
                Navigator.pop(context, currentPath);
              },
              child: const Text('选择此目录'),
            ),
        ],
      ),
      body: filesAsync.when(
        data: (files) {
          if (files.isEmpty) {
            return const Center(
              child: Text('此目录为空'),
            );
          }

          return ListView.builder(
            itemCount: files.length,
            itemBuilder: (context, index) {
              final file = files[index];
              
              if (!file.isDirectory) {
                return ListTile(
                  leading: const Icon(Icons.insert_drive_file, color: Colors.grey),
                  title: Text(file.name),
                  subtitle: Text(file.displaySize),
                  enabled: false,
                );
              }

              return ListTile(
                leading: Icon(
                  Icons.folder,
                  color: Theme.of(context).primaryColor,
                ),
                title: Text(file.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  navigateToPath(file.path);
                },
              );
            },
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
                onPressed: () {
                  ref.invalidate(fileBrowserProvider(params));
                },
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

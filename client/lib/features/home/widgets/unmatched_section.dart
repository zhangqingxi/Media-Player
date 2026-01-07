import 'package:flutter/material.dart';
import 'section_header.dart';

/// 未匹配区域
class UnmatchedSection extends StatelessWidget {
  const UnmatchedSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: '未匹配',
          onMoreTap: () {
            Navigator.pushNamed(context, '/unmatched');
          },
        ),
        const SizedBox(height: 16),
        _buildUnmatchedList(context),
      ],
    );
  }

  Widget _buildUnmatchedList(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;

    // TODO: 从 Provider 获取数据
    final unmatchedFiles = List.generate(
      3,
      (index) => _MockUnmatchedFile(
        id: 'unmatched_$index',
        fileName: 'Movie.Name.2024.1080p.BluRay.x264.mkv',
        filePath: '/storage/movies/Movie.Name.2024.1080p.BluRay.x264.mkv',
        fileSize: 2.5 * 1024 * 1024 * 1024, // 2.5GB
      ),
    );

    return Column(
      children: unmatchedFiles.map((file) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildUnmatchedCard(context, file, isWideScreen),
        );
      }).toList(),
    );
  }

  Widget _buildUnmatchedCard(
    BuildContext context,
    _MockUnmatchedFile file,
    bool isWideScreen,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey[300]!,
        ),
      ),
      child: Row(
        children: [
          // 文件图标
          Container(
            width: isWideScreen ? 60 : 50,
            height: isWideScreen ? 60 : 50,
            decoration: BoxDecoration(
              color: Colors.orange[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.video_file,
              size: isWideScreen ? 30 : 24,
              color: Colors.orange[700],
            ),
          ),
          const SizedBox(width: 16),

          // 文件信息
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.fileName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  _formatFileSize(file.fileSize),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // 操作按钮
          TextButton(
            onPressed: () {
              // TODO: 手动匹配
            },
            child: const Text('匹配'),
          ),
        ],
      ),
    );
  }

  String _formatFileSize(double bytes) {
    if (bytes < 1024) return '${bytes.toStringAsFixed(0)} B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

class _MockUnmatchedFile {
  final String id;
  final String fileName;
  final String filePath;
  final double fileSize;

  _MockUnmatchedFile({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.fileSize,
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/network/dio_client.dart';
import '../providers/storage_source_provider.dart';

class Cloud115AuthScreen extends ConsumerStatefulWidget {
  const Cloud115AuthScreen({super.key});

  @override
  ConsumerState<Cloud115AuthScreen> createState() => _Cloud115AuthScreenState();
}

class _Cloud115AuthScreenState extends ConsumerState<Cloud115AuthScreen> {
  final _nameController = TextEditingController();
  bool _isLoading = false;
  bool _isAuthorized = false;
  String? _authUrl;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _getAuthUrl() async {
    setState(() => _isLoading = true);

    try {
      final dio = ref.read(dioClientProvider);
      final response = await dio.post('/cloud115/auth');
      
      setState(() {
        _authUrl = response.data['auth_url'];
      });

      if (_authUrl != null) {
        final uri = Uri.parse(_authUrl!);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('请在浏览器中完成授权，授权完成后返回此页面'),
                duration: Duration(seconds: 5),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('获取授权链接失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _checkAuthStatus() async {
    setState(() => _isLoading = true);

    try {
      final dio = ref.read(dioClientProvider);
      final response = await dio.get('/cloud115/auth/status');
      
      if (response.data['authorized'] == true) {
        setState(() => _isAuthorized = true);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('授权成功！'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('尚未完成授权，请先授权')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('检查授权状态失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _submit() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入存储源名称')),
      );
      return;
    }

    if (!_isAuthorized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先完成 115 授权')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(storageSourceProvider.notifier).createStorageSource(
        name: _nameController.text,
        storageType: '115',
        config: 'authorized',
      );

      if (mounted) {
        Navigator.pop(context);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('115 网盘添加成功')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('添加失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('115网盘'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.orange.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange[700]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '需要授权 115 账号才能访问云盘',
                      style: TextStyle(
                        color: Colors.orange[700],
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // 授权步骤
          _buildStep(
            number: '1',
            title: '点击授权按钮',
            description: '将跳转到 115 授权页面',
            action: ElevatedButton.icon(
              onPressed: _isLoading ? null : _getAuthUrl,
              icon: const Icon(Icons.login),
              label: const Text('授权 115 账号'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          _buildStep(
            number: '2',
            title: '完成授权',
            description: '在浏览器中登录并授权',
          ),
          const SizedBox(height: 16),
          
          _buildStep(
            number: '3',
            title: '检查授权状态',
            description: '授权完成后点击检查',
            action: OutlinedButton.icon(
              onPressed: _isLoading ? null : _checkAuthStatus,
              icon: Icon(_isAuthorized ? Icons.check_circle : Icons.refresh),
              label: Text(_isAuthorized ? '已授权' : '检查授权状态'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                foregroundColor: _isAuthorized ? Colors.green : null,
              ),
            ),
          ),
          const SizedBox(height: 32),
          
          // 名称输入
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: '存储源名称',
              hintText: '例如：我的 115 网盘',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.label),
            ),
            enabled: _isAuthorized,
          ),
          const SizedBox(height: 24),
          
          // 提交按钮
          ElevatedButton(
            onPressed: (_isLoading || !_isAuthorized) ? null : _submit,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('添加'),
          ),
        ],
      ),
    );
  }

  Widget _buildStep({
    required String number,
    required String title,
    required String description,
    Widget? action,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  child: Text(number),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (action != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: action,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

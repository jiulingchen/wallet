import 'dart:async';
import 'package:flutter/material.dart';
import 'package:wallet/l10n/app_localizations.dart';
import 'package:wallet/services/cloud_sync_interface.dart';
import 'package:wallet/services/base_cloud_service.dart';

class CloudAuthScreen extends StatefulWidget {
  final CloudSyncInterface cloudSyncService;
  
  const CloudAuthScreen({
    super.key,
    required this.cloudSyncService,
  });

  @override
  State<CloudAuthScreen> createState() => _CloudAuthScreenState();
}

class _CloudAuthScreenState extends State<CloudAuthScreen> {
  bool _isLoading = true;
  bool _isAuthStarted = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // 延迟执行以确保context已经可用
    WidgetsBinding.instance.addPostFrameCallback((_) {
    _startAuth();
    });
  }

  Future<void> _startAuth() async {
    try {
      // 设置上下文以获取本地化资源
      if (widget.cloudSyncService is BaseCloudService) {
        (widget.cloudSyncService as BaseCloudService).setContext(context);
      }
      
      await widget.cloudSyncService.startAuthFlow();
      if (mounted) {
      setState(() {
        _isAuthStarted = true;
      });
      }
    } catch (e) {
      if (mounted) {
      setState(() {
          final l10n = AppLocalizations.of(context);
          _errorMessage = '${l10n?.startAuthorizationFailed ?? 'Failed to start authorization process'}: ${e.toString()}';
        _isLoading = false;
      });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n?.authorizeService ?? 'Authorize'} ${widget.cloudSyncService.serviceName}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _isLoading = true;
                _errorMessage = null;
              });
              _startAuth();
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final l10n = AppLocalizations.of(context);
    
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                l10n?.authorizationFailed ?? 'Authorization Failed',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(_errorMessage!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });
                  _startAuth();
                },
                child: Text(l10n?.retry ?? 'Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_isLoading && !_isAuthStarted) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(l10n?.preparingAuthorization ?? 'Preparing authorization...'),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (_isLoading)
          const LinearProgressIndicator(),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getServiceIcon(widget.cloudSyncService.serviceIcon),
                  size: 64,
                  color: Colors.blue,
                ),
                const SizedBox(height: 24),
                Text(
                  '${l10n?.authorizeService ?? 'Authorize'} ${widget.cloudSyncService.serviceName}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n?.completeAuthorizationInBrowser ?? 'Please complete the authorization process in the popup browser. After authorization, you will be redirected back to the app.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    _handleAuthCode('success_code');
                  },
                  child: Text(l10n?.authorizationCompleted ?? 'I have completed authorization'),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                  child: Text(l10n?.cancel ?? 'Cancel'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleAuthCode(String code) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 设置上下文以获取本地化资源
      if (widget.cloudSyncService is BaseCloudService) {
        (widget.cloudSyncService as BaseCloudService).setContext(context);
      }
      
      final success = await widget.cloudSyncService.handleAuthCallback(code);
      if (success) {
        Navigator.pop(context, true);
      } else {
        setState(() {
          final l10n = AppLocalizations.of(context);
          _errorMessage = l10n?.authorizationFailedRetry ?? 'Authorization failed, please retry';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        final l10n = AppLocalizations.of(context);
        _errorMessage = '${l10n?.processingAuthorizationFailed ?? 'Processing authorization callback failed'}: ${e.toString()}';
        _isLoading = false;
      });
    }
  }
  
  IconData _getServiceIcon(String iconName) {
    switch (iconName) {
      case 'dropbox':
        return Icons.folder;
      case 'apple':
        return Icons.apple;
      case 'huawei':
        return Icons.phone_android;
      case 'google_drive':
        return Icons.drive_folder_upload;
      default:
        return Icons.cloud;
    }
  }
}
import 'package:flutter/material.dart';

class SyncStatusTile extends StatelessWidget {
  final bool isConnected;
  final DateTime? lastSyncedAt;
  final VoidCallback? onSync;

  const SyncStatusTile({
    super.key,
    this.isConnected = false,
    this.lastSyncedAt,
    this.onSync,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        isConnected ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
        color: isConnected ? const Color(0xFF4CAF50) : null,
      ),
      title: Text(isConnected ? 'Connected' : 'Not connected'),
      subtitle:
          lastSyncedAt != null
              ? Text('Last synced: ${lastSyncedAt!.toLocal()}')
              : const Text('Sign in to enable cloud sync'),
      trailing:
          isConnected
              ? IconButton(icon: const Icon(Icons.sync), onPressed: onSync)
              : null,
    );
  }
}

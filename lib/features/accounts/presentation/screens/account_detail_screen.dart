import 'package:flutter/material.dart';

class AccountDetailScreen extends StatelessWidget {
  final int accountId;

  const AccountDetailScreen({super.key, required this.accountId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              // TODO: Navigate to edit
            },
          ),
        ],
      ),
      body: Center(child: Text('Account #$accountId')),
    );
  }
}

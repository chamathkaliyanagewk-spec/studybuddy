import 'package:flutter/material.dart';

/// Small cloud icon shown on items that are saved on this phone
/// but not yet confirmed by the server.
class SyncChip extends StatelessWidget {
  const SyncChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Saved on this device, waiting to sync',
      child: Icon(
        Icons.cloud_upload_outlined,
        size: 18,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

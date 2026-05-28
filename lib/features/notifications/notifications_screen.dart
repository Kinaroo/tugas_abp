import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/date_format.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/empty_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final notif = context.watch<NotificationProvider>();
    return Scaffold(
      appBar: AppBar(title: Text(l.notificationsTitle)),
      body: notif.items.isEmpty
          ? EmptyState(message: l.notificationsEmpty)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notif.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final n = notif.items[i];
                return Dismissible(
                  key: ValueKey(n.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => notif.markRead(n.id),
                  background: Container(
                    color: Colors.green,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: const Icon(Icons.mark_email_read, color: Colors.white),
                  ),
                  child: Card(
                    child: ListTile(
                      leading: Icon(
                        n.isRead ? Icons.mark_email_read_outlined : Icons.markunread,
                      ),
                      title: Text(n.title),
                      subtitle: Text(n.body),
                      trailing: Text(
                        formatDateTime(n.createdAt),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

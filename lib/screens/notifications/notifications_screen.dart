import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/app_services.dart';
import '../../services/auth_service.dart';
import '../../services/notification_repository.dart';
import '../../dev/state_harness.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_retry.dart';

/// Every order update the account has been sent, newest first.
///
/// The list is the notification documents themselves, so an update that the
/// bell counted is the same document that appears here, and marking it read is
/// the same write the bell's count follows.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  StreamSubscription<List<AppNotification>>? _feed;
  List<AppNotification>? _items;
  bool _failed = false;

  String? get _uid => AuthScope.maybeOf(context)?.user?.uid;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_feed == null) {
      _subscribe();
    }
  }

  void _subscribe() {
    final String? forced = forcedState('notifications');
    if (forced == 'error') {
      setState(() => _failed = true);
      return;
    }
    if (forced == 'empty') {
      setState(() => _items = const <AppNotification>[]);
      return;
    }
    if (forced == 'loading') {
      return;
    }
    final NotificationRepository? repo = AppServices.notifications;
    final String? uid = _uid;
    if (repo == null || uid == null) {
      setState(() => _items = const <AppNotification>[]);
      return;
    }
    _feed = repo
        .watch(uid)
        .listen(
          (List<AppNotification> items) {
            if (mounted) {
              setState(() {
                _items = items;
                _failed = false;
              });
            }
          },
          onError: (Object _) {
            if (mounted) {
              setState(() => _failed = true);
            }
          },
        );
  }

  Future<void> _markRead(AppNotification item) async {
    final String? uid = _uid;
    if (uid == null || item.read) {
      return;
    }
    await AppServices.notifications?.markRead(uid, item.id);
  }

  Future<void> _markAll() async {
    final String? uid = _uid;
    if (uid == null) {
      return;
    }
    await AppServices.notifications?.markAllRead(uid);
  }

  @override
  void dispose() {
    _feed?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<AppNotification>? items = _items;
    final bool anyUnread =
        items?.any((AppNotification item) => !item.read) ?? false;
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('Notifications'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: <Widget>[
          if (anyUnread)
            TextButton(onPressed: _markAll, child: const Text('Mark all read')),
        ],
      ),
      body: _failed
          ? ErrorRetry(
              message:
                  'The account could not be reached, so the updates did not load.',
              onRetry: () {
                setState(() {
                  _failed = false;
                  _items = null;
                });
                _feed?.cancel();
                _feed = null;
                _subscribe();
              },
            )
          : items == null
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing yet',
              message:
                  'Order updates arrive here: when an order is placed, '
                  'when the kitchen starts on it, and when it arrives.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (BuildContext context, int index) {
                final AppNotification item = items[index];
                return _NotificationTile(
                  item: item,
                  onTap: () => _markRead(item),
                );
              },
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.read
                ? AppColors.line
                : AppColors.primary.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: item.read ? AppColors.surfaceAlt : AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 19,
                color: item.read ? AppColors.muted : AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          item.title,
                          style: AppTextStyles.cardTitle.copyWith(
                            fontWeight: item.read
                                ? FontWeight.w600
                                : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!item.read)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(item.body, style: AppTextStyles.meta),
                  const SizedBox(height: 4),
                  Text(
                    _when(item.at),
                    style: AppTextStyles.meta.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _when(DateTime at) {
    final Duration age = DateTime.now().difference(at);
    if (age.inMinutes < 1) {
      return 'Just now';
    }
    if (age.inMinutes < 60) {
      return '${age.inMinutes} min ago';
    }
    if (age.inHours < 24) {
      return '${age.inHours} h ago';
    }
    return '${age.inDays} d ago';
  }
}

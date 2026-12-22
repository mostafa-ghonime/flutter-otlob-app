import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/design_system/brand/logo.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/widgets/empty_state.dart';
import 'package:otlob_app/widgets/nav_marks.dart';
import 'package:otlob_app/widgets/error_retry.dart';

/// Every order update the account has been sent, newest first.
///
/// The list is the notification documents themselves, so an update that the
/// bell counted is the same document that appears here, and marking it read is
/// the same write the bell's count follows.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  StreamSubscription<List<AppNotification>>? _feed;
  List<AppNotification>? _items;
  bool _failed = false;

  String? get _uid => ref.watch(authProvider)?.user?.uid;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_feed == null) {
      _subscribe();
    }
  }

  void _subscribe() {
    final forced = forcedState('notifications');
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
    final repo = ref.watch(notificationsProvider);
    final uid = _uid;
    if (repo == null || uid == null) {
      setState(() => _items = const <AppNotification>[]);
      return;
    }
    _feed = repo
        .watch(uid)
        .listen(
          (items) {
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
    final uid = _uid;
    if (uid == null || item.read) {
      return;
    }
    await ref.watch(notificationsProvider)?.markRead(uid, item.id);
  }

  Future<void> _markAll() async {
    final uid = _uid;
    if (uid == null) {
      return;
    }
    await ref.watch(notificationsProvider)?.markAllRead(uid);
  }

  @override
  void dispose() {
    unawaited(_feed?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final anyUnread = items?.any((item) => !item.read) ?? false;
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: Text('Notifications'),
        leading: FocusHalo(
          shape: BoxShape.circle,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Back',
            onPressed: () => context.popIfPossible(),
          ),
        ),
        actions: <Widget>[
          const OtlobMarkAction(),
          // The title and this action share one bar: at 200% text the action
          // overflowed it by 123 pixels, so it takes the width it can have and
          // shortens rather than pushing the bar off the screen.
          // The app bar's action slot is narrow, and at a large text size the
          // words do not fit in it: the action becomes its icon, with the same
          // sentence as its tooltip. Nothing is shrunk and nothing is clipped.
          if (anyUnread)
            if (MediaQuery.textScalerOf(context).scale(14) > 20)
              FocusHalo(
                shape: BoxShape.circle,
                child: IconButton(
                  onPressed: _markAll,
                  tooltip: 'Mark all read',
                  icon: const Icon(Icons.done_all_rounded),
                ),
              )
            else
              FocusHalo(
                radius: 10,
                child: TextButton(
                  onPressed: _markAll,
                  child: const Text('Mark all read'),
                ),
              ),
        ],
      ),
      body: _failed
          ? ErrorRetry(
              subject: 'Updates',
              message:
                  'The account could not be reached, so the updates did not load.',
              onRetry: () {
                setState(() {
                  _failed = false;
                  _items = null;
                });
                unawaited(_feed?.cancel());
                _feed = null;
                _subscribe();
              },
            )
          : items == null
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
          ? EmptyState(
              eyebrow: 'Notifications',
              mark: NavMarkKind.bell,
              tint: OtlobColors.tintBlue,
              // One line, so all three empty states put their button on the
              // same baseline: "here" is already the eyebrow's job.
              title: 'The kitchen will talk to you',
              message:
                  'When an order is placed, when the kitchen starts it, and '
                  'when it reaches your door.',
              actionLabel: 'Browse the menu',
              onAction: () => context.go(AppRoutes.explore),
              // The app bar sits above this state; centring on the whole screen
              // keeps it on the same line as the cart's and the orders' one.
              headerHeight:
                  kToolbarHeight + MediaQuery.paddingOf(context).top,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                return _NotificationTile(
                  item: item,
                  onTap: () => _markRead(item),
                );
              },
            ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FocusRing(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(OtlobRadius.field),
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
                borderRadius: BorderRadius.circular(OtlobRadius.chip),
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
                    _when(item.at, ref.watch(clockProvider)()),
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

  static String _when(DateTime at, DateTime now) {
    final age = now.difference(at);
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

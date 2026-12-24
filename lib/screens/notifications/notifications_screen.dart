import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/dev/state_harness.dart';
import 'package:otlob_app/motion/app_motion.dart';
import 'package:otlob_app/router/router_extensions.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/empty_state.dart';
import 'package:otlob_app/widgets/error_retry.dart';
import 'package:otlob_app/widgets/fade_slide_in.dart';
import 'package:otlob_app/widgets/nav_marks.dart';
import 'package:otlob_app/widgets/section_header.dart';
import 'package:otlob_app/widgets/shimmer.dart';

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
  // The rows enter on their own stagger; the skeleton holds the page for the
  // one frame it takes the list to join the tree, so no frame carries the
  // labels over an empty body.
  bool _entered = false;
  bool _entering = false;

  String? get _uid => ref.watch(authProvider)?.user?.uid;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_feed == null) {
      // The renders are decoded before the first row is built, so an icon never
      // lands a beat after the card it belongs to.
      unawaited(Icon3D.precacheAll(context));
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
    if (items != null && items.isNotEmpty && !_entered && !_entering) {
      _entering = true;
      // The skeleton stays under the rows until the entrance has landed, so
      // the page is never empty: the rows rise over the blocks they replace.
      Future<void>.delayed(AppMotion.base + AppMotion.staggerAt(2), () {
        if (mounted) {
          setState(() {
            _entered = true;
            _entering = false;
          });
        }
      });
    }
    final anyUnread = items?.any((item) => !item.read) ?? false;
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('Notifications'),
        leading: FocusHalo(
          shape: BoxShape.circle,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Back',
            onPressed: () => context.popIfPossible(),
          ),
        ),
        actions: <Widget>[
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
      // The skeleton holds the page under the rows until the entrance lands,
      // so no frame carries section labels over an empty body.
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (items != null && items.isNotEmpty && !_entered)
            const Positioned.fill(child: _NotificationsSkeleton()),
          if (_failed) ErrorRetry(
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
          else if (items == null)
            const _NotificationsSkeleton()
          else if (items.isEmpty)
            EmptyState(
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
          else
            _NotificationList(items: items, onOpen: _markRead),
        ],
      ),
    );
  }
}

/// The updates themselves: today's under one label, the rest under another.
///
/// The list is read newest first and never re-sorted: an update that moves
/// while it is being read is a list you have to search twice.
class _NotificationList extends StatelessWidget {
  const _NotificationList({required this.items, required this.onOpen});

  final List<AppNotification> items;
  final Future<void> Function(AppNotification) onOpen;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = <AppNotification>[];
    final earlier = <AppNotification>[];
    for (final item in items) {
      final at = item.at.toLocal();
      final sameDay =
          at.year == now.year && at.month == now.month && at.day == now.day;
      (sameDay ? today : earlier).add(item);
    }
    var step = 0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
      children: <Widget>[
        if (today.isNotEmpty) ...<Widget>[
          FadeSlideIn(
            delay: AppMotion.staggerAt(step),
            child: const SectionHeader(title: 'Today', eyebrow: true),
          ),
          const SizedBox(height: 10),
          for (final item in today)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FadeSlideIn(
                delay: AppMotion.staggerAt(step++),
                child: _NotificationTile(item: item, onTap: () => onOpen(item)),
              ),
            ),
        ],
        if (earlier.isNotEmpty) ...<Widget>[
          if (today.isNotEmpty) const SizedBox(height: 12),
          FadeSlideIn(
            delay: AppMotion.staggerAt(step),
            child: const SectionHeader(title: 'Earlier', eyebrow: true),
          ),
          const SizedBox(height: 10),
          for (final item in earlier)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FadeSlideIn(
                delay: AppMotion.staggerAt(step++),
                child: _NotificationTile(item: item, onTap: () => onOpen(item)),
              ),
            ),
        ],
      ],
    );
  }
}

/// The list before the list: the same rows, drawn as blocks, so the screen is
/// the shape of what is coming rather than a spinner in the middle of nothing.
class _NotificationsSkeleton extends StatelessWidget {
  const _NotificationsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
      children: <Widget>[
        const ShimmerBox(height: 12, width: 70, radius: 6),
        const SizedBox(height: 12),
        for (var i = 0; i < 4; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: ShimmerBox(height: 92),
          ),
      ],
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
      radius: OtlobRadius.lg,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(OtlobRadius.lg),
          border: Border.all(
            color: item.read
                ? AppColors.line
                : AppColors.primary.withValues(alpha: 0.38),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // The update is a thing that happened, not a control: the render
            // sits on its own pastel ground, the same one the profile tiles
            // use, and dims once the update has been read.
            Opacity(
              opacity: item.read ? 0.72 : 1,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: item.read ? AppColors.surfaceAlt : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(OtlobRadius.chip),
                ),
                alignment: Alignment.center,
                child: Icon3D(_iconFor(item.kind), size: 26),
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
                  const SizedBox(height: 5),
                  Text(
                    _when(item.at, ref.watch(clockProvider)()),
                    style: AppTextStyles.meta.copyWith(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One render per kind of update: a move, a kitchen at work, a delivery, a
  /// cancellation, news. Anything the app does not recognise keeps the parcel.
  static String _iconFor(String kind) => switch (kind) {
    'on_the_way' => 'delivery',
    'preparing' => 'cooking',
    'delivered' => 'check',
    'cancelled' => 'cross',
    'news' => 'store',
    _ => 'package',
  };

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

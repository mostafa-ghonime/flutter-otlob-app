import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/core/result.dart';
import 'package:otlob_app/design_system/components/focus_ring.dart';
import 'package:otlob_app/design_system/tokens/radius.dart';
import 'package:otlob_app/models/nearby_place.dart';
import 'package:otlob_app/services/nearby_places_api.dart';
import 'package:otlob_app/services/nearby_places_repository.dart';
import 'package:otlob_app/state/nearby_providers.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/theme/app_text_styles.dart';
import 'package:otlob_app/widgets/identity_tile.dart';
import 'package:otlob_app/widgets/section_header.dart';

/// Real restaurants around the user, from OpenStreetMap, with the credit the
/// licence asks for and a state for every way the request can end.
///
/// The list is deliberately not dressed as a menu: these places have no price,
/// no photograph and no menu in the source, so each row shows a name and where
/// it is, and the picture space carries the designed missing state rather than
/// a stock photograph borrowed to fill it.
class NearbyPlacesSection extends ConsumerWidget {
  const NearbyPlacesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Result<NearbyPlacesSnapshot>> nearby = ref.watch(
      nearbyPlacesProvider,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(
          title: 'Around you',
          subtitle: 'Real places near Cairo, from OpenStreetMap',
          eyebrow: true,
        ),
        const SizedBox(height: 12),
        nearby.when(
          loading: () => const _NearbyLoading(),
          error: (Object error, StackTrace stack) => _NearbyProblem(
            message: 'The place list could not be read.',
            onRetry: () => ref.invalidate(nearbyPlacesProvider),
          ),
          data: (Result<NearbyPlacesSnapshot> result) => result.fold(
            ok: (NearbyPlacesSnapshot snapshot) =>
                _NearbyList(snapshot: snapshot),
            fail: (Failure failure) => _NearbyProblem(
              message: failure.message,
              onRetry: () => ref.invalidate(nearbyPlacesProvider),
            ),
          ),
        ),
      ],
    );
  }
}

class _NearbyList extends StatelessWidget {
  const _NearbyList({required this.snapshot});

  /// How many places the section draws before it stops.
  static const int _shown = 6;

  final NearbyPlacesSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (snapshot.staleBecause != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.cloud_off_rounded,
                  size: 15,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Showing the places saved on this device. '
                    '${snapshot.staleBecause}',
                    style: AppTextStyles.meta.copyWith(color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
        // Six is what the section shows: the list is a glance at what is near,
        // not a directory, and twenty-four rows would bury the button below it.
        for (final NearbyPlace place in snapshot.places.take(_shown))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _NearbyRow(place: place),
          ),
        const SizedBox(height: 2),
        Row(
          children: <Widget>[
            const Icon(Icons.map_outlined, size: 13, color: AppColors.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                NominatimNearbyPlacesApi.attribution,
                style: AppTextStyles.meta.copyWith(
                  color: AppColors.muted,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _NearbyRow extends StatelessWidget {
  const _NearbyRow({required this.place});

  final NearbyPlace place;

  /// True when the text carries Arabic letters, which decides how the line is
  /// ordered. Detecting it on the string beats guessing from the locale: the
  /// name of a place is Latin and its street is often Arabic in the same row.
  static bool _isArabic(String text) =>
      RegExp(r'[\u0600-\u06FF]').hasMatch(text);

  @override
  Widget build(BuildContext context) {
    final String? address = place.addressLine;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(OtlobRadius.field),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: <Widget>[
          // The place's own initial, not the app's mark: the mark belongs where
          // the app speaks, and a column of identical marks down a list of
          // third parties reads as a broken image, not as a brand.
          IdentityTile(name: place.name),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  place.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle,
                ),
                if (address != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    // An Arabic address is laid out as an Arabic run, so the
                    // house number sits where an Arabic reader expects it
                    // instead of being pushed to the far left of a Latin line.
                    textDirection: _isArabic(address)
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    textAlign: TextAlign.left,
                    style: AppTextStyles.meta.copyWith(color: AppColors.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NearbyLoading extends StatelessWidget {
  const _NearbyLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(OtlobRadius.field),
              ),
            ),
          ),
      ],
    );
  }
}

/// The switched-off state, which is the one a bad connection actually shows.
class _NearbyProblem extends StatelessWidget {
  const _NearbyProblem({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(OtlobRadius.xl),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.cloud_off_rounded,
                  size: 18,
                  color: AppColors.primaryStrong,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.bodyMuted.copyWith(fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: FocusHalo(
              radius: 10,
              child: TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryStrong,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Try again',
                  style: AppTextStyles.button.copyWith(
                    fontSize: 13,
                    color: AppColors.primaryStrong,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

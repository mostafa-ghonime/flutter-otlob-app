import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/screens/gallery/motion_demo.dart';
import 'package:otlob_app/widgets/primary_button.dart';

/// The component gallery: every primitive, in every state it has, on one page.
///
/// It is not a style guide to read, it is a page to use. Hover a button, tab
/// through the row, hold one down, and the states the direction defines answer
/// in the same way everywhere. The video at the style gate is recorded from
/// this screen and from the three screens that come with it.
class ComponentGalleryScreen extends StatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState extends State<ComponentGalleryScreen> {
  bool _loading = false;
  int _selectedChip = 1;
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OtlobColors.paper,
      appBar: AppBar(
        backgroundColor: OtlobColors.paper,
        surfaceTintColor: Colors.transparent,
        title: const Text('Components'),
        titleTextStyle: OtlobType.section,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          OtlobSpace.screen,
          OtlobSpace.xs,
          OtlobSpace.screen,
          OtlobSpace.xxl,
        ),
        children: <Widget>[
          _section('Buttons'),
          _label('Default, hover, focus, pressed, loading, disabled'),
          const SizedBox(height: OtlobSpace.xs),
          PrimaryButton(
            label: 'Add to cart',
            trailingLabel: '200 EGP',
            onPressed: () {},
          ),
          const SizedBox(height: OtlobSpace.sm),
          PrimaryButton(
            label: 'Continue to checkout',
            autofocus: true,
            onPressed: () {},
          ),
          const SizedBox(height: OtlobSpace.sm),
          PrimaryButton(
            label: _loading ? 'Placing order' : 'Place order',
            isLoading: _loading,
            onPressed: () {
              setState(() => _loading = true);
              Future<void>.delayed(const Duration(milliseconds: 1400), () {
                if (mounted) {
                  setState(() => _loading = false);
                }
              });
            },
          ),
          const SizedBox(height: OtlobSpace.sm),
          const PrimaryButton(label: 'Out of stock', onPressed: null),
          const SizedBox(height: OtlobSpace.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: PrimaryButton(
                  label: 'Soft',
                  tone: ButtonTone.soft,
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: OtlobSpace.sm),
              Expanded(
                child: PrimaryButton(
                  label: 'Ghost',
                  tone: ButtonTone.ghost,
                  onPressed: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: OtlobSpace.xl),
          _section('Fields'),
          _label('Rest, focused, filled, error'),
          const SizedBox(height: OtlobSpace.xs),
          _Field(label: 'Email', hint: 'you@example.com', controller: _email),
          const SizedBox(height: OtlobSpace.sm),
          const _Field(
            label: 'Full name',
            hint: 'Mostafa Ghonime',
            filled: true,
          ),
          const SizedBox(height: OtlobSpace.sm),
          const _Field(
            label: 'Phone',
            hint: '0100 000 0000',
            error: 'That number is one digit short.',
          ),
          const SizedBox(height: OtlobSpace.xl),
          _section('Chips'),
          _label('Selected, rest, disabled'),
          const SizedBox(height: OtlobSpace.xs),
          Wrap(
            spacing: OtlobSpace.xs,
            children: <Widget>[
              for (int i = 0; i < 4; i++)
                _Chip(
                  label: <String>['Cake', 'Donuts', 'Salad', 'Latte'][i],
                  selected: _selectedChip == i,
                  onTap: () => setState(() => _selectedChip = i),
                ),
              const _Chip(label: 'Disabled', selected: false),
            ],
          ),
          const SizedBox(height: OtlobSpace.xl),
          _section('Surfaces'),
          _label('A card at rest, and the ring the keyboard draws on it'),
          const SizedBox(height: OtlobSpace.xs),
          // A specimen, named as one: the page draws no shop, because it has
          // not asked the shop anything.
          const _SurfaceCard(
            title: 'Specimen card',
            line: "A card on the app's own surface, at rest",
          ),
          const SizedBox(height: OtlobSpace.sm),
          const _SurfaceCard(
            title: 'Focus me with Tab',
            line: 'The ring is the coral, 2px, with a 4px halo at 18%',
            autofocus: true,
          ),
          const SizedBox(height: OtlobSpace.xl),
          _section('Motion'),
          _label('Stagger rise, number roll, badge pop, and the ring landing'),
          const SizedBox(height: OtlobSpace.xs),
          const MotionDemo(),
          const SizedBox(height: OtlobSpace.xl),
          _section('The rules behind it'),
          const _Rule(
            'The fill is coral, the label is ink.',
            'White on the coral measured 2.76:1. Ink on it is 6.38:1, so the '
                'button keeps the frame colour and changes what sits on it.',
          ),
          const _Rule(
            'Focus is not hover.',
            'Hover lifts a surface by one elevation step. Focus draws the ring, '
                'and only the keyboard draws it, so a finger never leaves a '
                'ring behind.',
          ),
          const _Rule(
            'Nothing animates past 160ms here.',
            'A press answers in 120, the ring in 160, a hover in 120. The slow '
                'motions belong to page changes and the logo, not to a control.',
          ),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: OtlobSpace.md, bottom: 2),
      child: Text(title, style: OtlobType.screenTitle),
    );
  }

  Widget _label(String text) =>
      Text(text, style: OtlobType.meta.copyWith(color: OtlobColors.muted));
}

class _Field extends StatefulWidget {
  const _Field({
    required this.label,
    required this.hint,
    this.controller,
    this.filled = false,
    this.error,
  });

  final String label;
  final String hint;
  final TextEditingController? controller;
  final bool filled;
  final String? error;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final border = widget.error != null
        ? OtlobColors.danger
        : _focused
        ? OtlobColors.brandStrong
        : OtlobColors.line;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(widget.label, style: OtlobType.label),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: OtlobMotion.fast,
          curve: OtlobMotion.enter,
          decoration: BoxDecoration(
            color: OtlobColors.surface,
            borderRadius: BorderRadius.circular(OtlobRadius.field),
            border: Border.all(
              color: border,
              width: _focused || widget.error != null ? 1.5 : 1,
            ),
            boxShadow: OtlobFocus.shadows(focused: _focused),
          ),
          child: Focus(
            onFocusChange: (value) => setState(() => _focused = value),
            child: TextField(
              controller: widget.controller,
              style: OtlobType.body.copyWith(color: OtlobColors.ink),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: OtlobType.body.copyWith(color: OtlobColors.muted),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 15,
                ),
              ),
            ),
          ),
        ),
        if (widget.error != null) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            widget.error!,
            style: OtlobType.meta.copyWith(color: OtlobColors.danger),
          ),
        ],
      ],
    );
  }
}

class _Chip extends StatefulWidget {
  const _Chip({required this.label, required this.selected, this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  State<_Chip> createState() => _ChipState();
}

class _ChipState extends State<_Chip> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return FocusableActionDetector(
      enabled: enabled,
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: OtlobMotion.fast,
          curve: OtlobMotion.enter,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: widget.selected
                ? OtlobColors.brandSoft
                : OtlobColors.surface,
            borderRadius: BorderRadius.circular(OtlobRadius.chip),
            border: Border.all(
              color: widget.selected
                  ? OtlobColors.brandStrong
                  : OtlobColors.line,
            ),
            boxShadow: OtlobFocus.shadows(focused: _focused),
          ),
          child: Text(
            widget.label,
            style: OtlobType.meta.copyWith(
              color: !enabled
                  ? OtlobColors.muted.withValues(alpha: 0.6)
                  : widget.selected
                  ? OtlobColors.brandStrong
                  : OtlobColors.body,
              fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _SurfaceCard extends StatefulWidget {
  const _SurfaceCard({
    required this.title,
    required this.line,
    this.autofocus = false,
  });

  final String title;
  final String line;
  final bool autofocus;

  @override
  State<_SurfaceCard> createState() => _SurfaceCardState();
}

class _SurfaceCardState extends State<_SurfaceCard> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      autofocus: widget.autofocus,
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      onShowHoverHighlight: (value) => setState(() => _hovered = value),
      child: AnimatedContainer(
        duration: OtlobMotion.fast,
        curve: OtlobMotion.enter,
        padding: const EdgeInsets.all(OtlobSpace.md),
        decoration: BoxDecoration(
          color: OtlobColors.surface,
          borderRadius: BorderRadius.circular(OtlobRadius.card),
          border: Border.all(color: OtlobColors.line),
          boxShadow: _focused
              ? OtlobFocus.shadows(focused: true)
              : _hovered
              ? OtlobElevation.mid
              : OtlobElevation.low,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(widget.title, style: OtlobType.cardTitle),
            const SizedBox(height: 4),
            Text(widget.line, style: OtlobType.meta),
          ],
        ),
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: OtlobSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: OtlobType.cardTitle),
          const SizedBox(height: 3),
          Text(body, style: OtlobType.bodyMuted),
        ],
      ),
    );
  }
}

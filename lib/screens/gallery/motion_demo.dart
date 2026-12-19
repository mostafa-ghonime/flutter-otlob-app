import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/widgets/primary_button.dart';

/// The motion section, played rather than described: the four order states
/// arrive in a stagger, the total rolls up on each step, the badge pops with
/// it, and the keyboard ring lands on the button. A motion cannot be judged
/// from a still, so this section runs its own script on the app's own timing.
class MotionDemo extends StatefulWidget {
  const MotionDemo({super.key});

  @override
  State<MotionDemo> createState() => _MotionDemoState();
}

class _MotionDemoState extends State<MotionDemo> {
  final FocusNode _placeOrder = FocusNode();
  final List<Timer> _script = <Timer>[];
  num _total = 200;

  @override
  void initState() {
    super.initState();
    // Four steps of the total, 600ms apart, then the ring.
    for (var step = 1; step <= 4; step++) {
      _script.add(
        Timer(Duration(milliseconds: 500 + 600 * (step - 1)), () {
          if (mounted) {
            setState(() => _total += 45);
          }
        }),
      );
    }
    _script.add(
      Timer(const Duration(milliseconds: 2900), () {
        if (mounted) {
          _placeOrder.requestFocus();
        }
      }),
    );
  }

  @override
  void dispose() {
    for (final timer in _script) {
      timer.cancel();
    }
    _placeOrder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < 4; i++)
          StaggerRise(
            index: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: OtlobSpace.xs),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.local_shipping_outlined,
                    size: 18,
                    color: OtlobColors.brandStrong,
                  ),
                  const SizedBox(width: OtlobSpace.xs),
                  Text(
                    <String>[
                      'Order placed',
                      'In the kitchen',
                      'On the way',
                      'Delivered',
                    ][i],
                    style: OtlobType.body,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: OtlobSpace.sm),
        Row(
          children: <Widget>[
            NumberRoll(value: _total, suffix: ' EGP', style: OtlobType.price),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: OtlobColors.brand,
                borderRadius: BorderRadius.circular(OtlobRadius.pill),
              ),
              child: BadgePop(count: _total ~/ 45),
            ),
          ],
        ),
        const SizedBox(height: OtlobSpace.sm),
        PrimaryButton(
          label: 'Place order',
          focusNode: _placeOrder,
          onPressed: () {},
        ),
      ],
    );
  }
}

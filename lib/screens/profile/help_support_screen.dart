import 'package:flutter/material.dart';

import '../../services/app_services.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/staggered_list_view.dart';

/// The questions people actually ask, and a form that opens a request on the
/// account instead of pointing at a mailbox nobody reads.
class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  static const List<List<String>> _faq = <List<String>>[
    <String>[
      'Where is my order?',
      'Open My Orders and tap the order. The tracking screen shows the step it is on: placed, in the kitchen, on the way, delivered. It reads from the order document, so it is the same state the restaurant sees.',
    ],
    <String>[
      'Can I change an order after placing it?',
      'An order is history the moment it is placed: the app cannot edit or delete it. Message us with the order number within two minutes and we stop it at the kitchen if it has not started.',
    ],
    <String>[
      'How do refunds work?',
      'A cancelled order is refunded to the original payment method within three working days. The cancellation shows on the order itself, not only in a message.',
    ],
    <String>[
      'Why does the total include VAT?',
      'Prices on the menu are before tax. Checkout adds 14% VAT and the delivery fee, and the total on the order is the amount charged.',
    ],
    <String>[
      'Which addresses can I use?',
      'The ones saved under My Address. The default address is the one checkout starts with, and you can change it there at any time.',
    ],
  ];

  static const List<String> _topics = <String>[
    'An order',
    'Payment or refund',
    'My account',
    'Something else',
  ];

  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _message = TextEditingController();
  String _topic = _topics.first;
  bool _sending = false;
  String? _ticket;

  String get _uid => AuthScope.maybeOf(context)?.user?.uid ?? 'local';

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_form.currentState?.validate() != true) {
      return;
    }
    setState(() => _sending = true);
    final String ticket = await AppServices.profile?.sendSupportRequest(
          _uid,
          topic: _topic,
          message: _message.text.trim(),
        ) ??
        'SR-local';
    if (!mounted) {
      return;
    }
    setState(() {
      _sending = false;
      _ticket = ticket;
      _message.clear();
    });
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('Help & Support'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: StaggeredListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        children: <Widget>[
          Text('Common questions', style: AppTextStyles.screenTitle),
          const SizedBox(height: 4),
          Text('Tap a question to open the answer.', style: AppTextStyles.meta),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: <Widget>[
                for (int i = 0; i < _faq.length; i++)
                  Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      title: Text(_faq[i][0], style: AppTextStyles.cardTitle),
                      iconColor: AppColors.primary,
                      collapsedIconColor: AppColors.muted,
                      children: <Widget>[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(_faq[i][1], style: AppTextStyles.body),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Still stuck? Write to us', style: AppTextStyles.section),
          const SizedBox(height: 4),
          Text('We answer within a day, from 9am to 11pm.', style: AppTextStyles.meta),
          const SizedBox(height: 14),
          if (_ticket != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.successSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.success),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.check_circle, color: AppColors.success),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Request $_ticket is with us', style: AppTextStyles.cardTitle),
                        const SizedBox(height: 3),
                        Text(
                          'It is saved on your account, so you can quote the number and we see the whole history.',
                          style: AppTextStyles.meta,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            Form(
              key: _form,
              child: Column(
                children: <Widget>[
                  DropdownButtonFormField<String>(
                    initialValue: _topic,
                    decoration: const InputDecoration(labelText: 'What is it about?'),
                    items: <DropdownMenuItem<String>>[
                      for (final String topic in _topics)
                        DropdownMenuItem<String>(value: topic, child: Text(topic)),
                    ],
                    onChanged: (String? value) {
                      if (value != null) {
                        setState(() => _topic = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _message,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Tell us what happened',
                      hintText: 'Order number if you have one, and what went wrong.',
                    ),
                    validator: (String? value) => (value ?? '').trim().length < 10
                        ? 'A sentence or two is enough, but we need something to go on.'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: _sending ? 'Sending' : 'Send request',
                    icon: Icons.send_rounded,
                    onPressed: _sending ? null : _send,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/validators.dart';
import '../../models/flash_card.dart';
import '../../viewmodels/card_view_model.dart';
import '../../widgets/snack_messages.dart';

/// Create a card for [deckId], or edit an existing one when [card] is given.
class CardFormScreen extends StatefulWidget {
  const CardFormScreen({super.key, required this.deckId, this.card});

  final String deckId;
  final FlashCard? card;

  @override
  State<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends State<CardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionFocus = FocusNode();
  late final TextEditingController _question =
      TextEditingController(text: widget.card?.question);
  late final TextEditingController _answer =
      TextEditingController(text: widget.card?.answer);
  bool _saving = false;

  bool get _isEditing => widget.card != null;

  @override
  void dispose() {
    _question.dispose();
    _answer.dispose();
    _questionFocus.dispose();
    super.dispose();
  }

  Future<void> _save({required bool addAnother}) async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final vm = context.read<CardViewModel>();
    final ok = _isEditing
        ? await vm.updateCard(
            widget.card!.id,
            question: _question.text,
            answer: _answer.text,
          )
        : await vm.createCard(
            deckId: widget.deckId,
            question: _question.text,
            answer: _answer.text,
          );

    if (!mounted) return;
    setState(() => _saving = false);

    if (!ok) {
      showMessage(context, vm.error ?? 'Could not save the card.');
      return;
    }

    showSavedMessage(context, 'Card');
    if (addAnother) {
      _question.clear();
      _answer.clear();
      _formKey.currentState!.reset();
      _questionFocus.requestFocus();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit card' : 'New card')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _question,
                  focusNode: _questionFocus,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: AppConstants.maxCardTextLength,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Question (front)',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => Validators.requiredText(
                    v,
                    label: 'Question',
                    maxLength: AppConstants.maxCardTextLength,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _answer,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: AppConstants.maxCardTextLength,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Answer (back)',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => Validators.requiredText(
                    v,
                    label: 'Answer',
                    maxLength: AppConstants.maxCardTextLength,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : () => _save(addAnother: false),
                  child: Text(_isEditing ? 'Save changes' : 'Save card'),
                ),
                if (!_isEditing) ...[
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _saving ? null : () => _save(addAnother: true),
                    child: const Text('Save and add another'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

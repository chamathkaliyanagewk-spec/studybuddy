import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/validators.dart';
import '../../models/deck.dart';
import '../../viewmodels/deck_view_model.dart';
import '../../widgets/snack_messages.dart';

/// Create a new deck, or edit an existing one when [deck] is given.
class DeckFormScreen extends StatefulWidget {
  const DeckFormScreen({super.key, this.deck});

  final Deck? deck;

  @override
  State<DeckFormScreen> createState() => _DeckFormScreenState();
}

class _DeckFormScreenState extends State<DeckFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title =
      TextEditingController(text: widget.deck?.title);
  late final TextEditingController _description =
      TextEditingController(text: widget.deck?.description);
  bool _saving = false;

  bool get _isEditing => widget.deck != null;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final vm = context.read<DeckViewModel>();
    final ok = _isEditing
        ? await vm.updateDeck(
            widget.deck!.id,
            title: _title.text,
            description: _description.text,
          )
        : await vm.createDeck(
            title: _title.text,
            description: _description.text,
          );

    if (!mounted) return;
    setState(() => _saving = false);

    if (ok) {
      showSavedMessage(context, 'Deck');
      Navigator.of(context).pop();
    } else {
      showMessage(context, vm.error ?? 'Could not save the deck.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit deck' : 'New deck')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _title,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  maxLength: AppConstants.maxTitleLength,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Biology - Cells',
                  ),
                  validator: (v) => Validators.requiredText(
                    v,
                    label: 'Title',
                    maxLength: AppConstants.maxTitleLength,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _description,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: AppConstants.maxDescriptionLength,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                  ),
                  validator: (v) => (v ?? '').trim().length >
                          AppConstants.maxDescriptionLength
                      ? 'Description is too long'
                      : null,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEditing ? 'Save changes' : 'Create deck'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

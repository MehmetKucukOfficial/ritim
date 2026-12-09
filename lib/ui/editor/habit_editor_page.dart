import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/habits_bloc.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';

/// Yeni alışkanlık ekleme ve var olanı düzenleme sayfası.
class HabitEditorPage extends StatefulWidget {
  const HabitEditorPage({super.key, this.habit});

  /// Düzenlenecek alışkanlık; `null` ise yeni alışkanlık oluşturulur.
  final Habit? habit;

  static Route<void> route({Habit? habit}) => MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => HabitEditorPage(habit: habit),
      );

  @override
  State<HabitEditorPage> createState() => _HabitEditorPageState();
}

class _HabitEditorPageState extends State<HabitEditorPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late String _emoji;
  late int _colorValue;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _name = TextEditingController(text: habit?.name ?? '');
    _emoji = habit?.emoji ?? habitEmojis.first;
    _colorValue = habit?.colorValue ?? habitColorValues.first;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bloc = context.read<HabitsBloc>();
    final name = _name.text.trim();
    final habit = widget.habit;
    bloc.add(
      habit == null
          ? HabitAdded(name: name, emoji: _emoji, colorValue: _colorValue)
          : HabitEdited(
              id: habit.id,
              name: name,
              emoji: _emoji,
              colorValue: _colorValue,
            ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(_colorValue);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Alışkanlığı düzenle' : 'Yeni alışkanlık'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(onPressed: _save, child: const Text('Kaydet')),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _Preview(name: _name, emoji: _emoji, color: color),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              autofocus: !_isEditing,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Ad',
                hintText: 'Örn. 2 litre su iç',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Alışkanlığa bir ad ver'
                  : null,
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 12),
            Text('Simge', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final emoji in habitEmojis)
                  _EmojiOption(
                    emoji: emoji,
                    color: color,
                    selected: emoji == _emoji,
                    onTap: () => setState(() => _emoji = emoji),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Renk', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final value in habitColorValues)
                  _ColorOption(
                    color: Color(value),
                    selected: value == _colorValue,
                    onTap: () => setState(() => _colorValue = value),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Kullanıcının seçimlerini canlı olarak gösteren önizleme kartı.
class _Preview extends StatelessWidget {
  const _Preview({required this.name, required this.emoji, required this.color});

  final TextEditingController name;
  final String emoji;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.22),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Text(
                emoji,
                key: ValueKey(emoji),
                style: const TextStyle(fontSize: 28),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: name,
              builder: (context, value, _) {
                final text = value.text.trim();
                return Text(
                  text.isEmpty ? 'Alışkanlık adı' : text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: text.isEmpty
                        ? theme.colorScheme.onSurfaceVariant
                        : theme.colorScheme.onSurface,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmojiOption extends StatelessWidget {
  const _EmojiOption({
    required this.emoji,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Simge $emoji',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.2)
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          child: Text(emoji, style: const TextStyle(fontSize: 24)),
        ),
      ),
    );
  }
}

class _ColorOption extends StatelessWidget {
  const _ColorOption({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Renk seç',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.15 : 1,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.onSurface : Colors.transparent,
                width: 3,
              ),
            ),
            child: selected
                ? Icon(Icons.check_rounded, size: 20, color: onColor(color))
                : null,
          ),
        ),
      ),
    );
  }
}

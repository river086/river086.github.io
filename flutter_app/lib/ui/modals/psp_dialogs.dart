import 'package:flutter/material.dart';

// Every dialog here returns null on cancel/dismiss, and the caller must
// treat null as "do nothing" -- never substitute a fallback default and
// proceed anyway (the bug the TS port had with window.prompt() returning
// null on Cancel and `?? someDefault` silently accepting it).

Future<String?> showProjectNameDialog(BuildContext context) {
  return _showFormDialog<String>(
    context,
    title: 'New PSP project',
    fields: (form) => [_TextField(key: 'name', label: 'Project name', form: form)],
    onSubmit: (values) => values['name'] ?? '',
  );
}

Future<({String title, double hours})?> showTaskDialog(BuildContext context) {
  return _showFormDialog(
    context,
    title: 'New PSP task',
    fields: (form) => [
      _TextField(key: 'title', label: 'Task title', form: form),
      _TextField(key: 'hours', label: 'Estimated hours', form: form, numeric: true),
    ],
    onSubmit: (values) {
      final hours = double.tryParse(values['hours'] ?? '');
      if (hours == null || hours <= 0) return null;
      return (title: values['title'] ?? '', hours: hours);
    },
  );
}

Future<double?> showRecordTimeDialog(BuildContext context) {
  return _showFormDialog<double>(
    context,
    title: 'Record PSP time',
    fields: (form) => [_TextField(key: 'hours', label: 'Hours worked', form: form, numeric: true)],
    onSubmit: (values) {
      final hours = double.tryParse(values['hours'] ?? '');
      return (hours == null || hours <= 0) ? null : hours;
    },
  );
}

Future<({int defects, int loc})?> showRecordDefectsDialog(BuildContext context) {
  return _showFormDialog(
    context,
    title: 'Record defects',
    fields: (form) => [
      _TextField(key: 'defects', label: 'Defects found', form: form, numeric: true),
      _TextField(key: 'loc', label: 'Lines of code reviewed', form: form, numeric: true),
    ],
    onSubmit: (values) {
      final defects = int.tryParse(values['defects'] ?? '');
      final loc = int.tryParse(values['loc'] ?? '');
      if (defects == null || defects < 0 || loc == null || loc <= 0) return null;
      return (defects: defects, loc: loc);
    },
  );
}

// Generic small form dialog: collects text field values keyed by name,
// calls onSubmit to validate + convert on "Save". If onSubmit returns null
// (invalid input) the dialog stays open; Cancel/barrier-dismiss resolves
// the returned Future with null.
Future<T?> _showFormDialog<T>(
  BuildContext context, {
  required String title,
  required List<_TextField> Function(_FormState form) fields,
  required T? Function(Map<String, String> values) onSubmit,
}) {
  final form = _FormState();
  return showDialog<T>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final field in fields(form))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      autofocus: true,
                      decoration: InputDecoration(labelText: field.label),
                      keyboardType: field.numeric
                          ? const TextInputType.numberWithOptions(decimal: true)
                          : TextInputType.text,
                      onChanged: (v) => form.values[field.key] = v,
                    ),
                  ),
                if (form.error != null)
                  Text(form.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
              FilledButton(
                onPressed: () {
                  final result = onSubmit(form.values);
                  if (result == null) {
                    setState(() => form.error = 'Please enter a valid value.');
                    return;
                  }
                  Navigator.of(context).pop(result);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );
}

class _FormState {
  final Map<String, String> values = {};
  String? error;
}

class _TextField {
  const _TextField({required this.key, required this.label, required this.form, this.numeric = false});

  final String key;
  final String label;
  final _FormState form;
  final bool numeric;
}

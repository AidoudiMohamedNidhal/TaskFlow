import 'package:flutter/material.dart';
import '../services/api.dart';

const priorities = {'HIGH': 'Haute', 'MEDIUM': 'Moyenne', 'LOW': 'Basse'};
String dateLabel(String iso) {
  final d = DateTime.parse(iso);
  return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class TaskEditor extends StatefulWidget {
  final Api api;
  final List<Map<String, dynamic>> categories;
  final Map<String, dynamic>? task;
  const TaskEditor({
    super.key,
    required this.api,
    required this.categories,
    this.task,
  });
  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  final form = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.task?['title']);
  late final description = TextEditingController(
    text: widget.task?['description'],
  );
  late String priority = widget.task?['priority'] ?? 'MEDIUM';
  late String? category = widget.task?['categoryId'];
  late DateTime due = widget.task == null
      ? DateTime.now().add(const Duration(days: 1))
      : DateTime.parse(widget.task!['dueDate']);
  bool busy = false;
  String? error;
  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.api.request(
        widget.task == null ? 'POST' : 'PUT',
        widget.task == null ? '/taches' : '/taches/${widget.task!['id']}',
        {
          'title': title.text.trim(),
          'description': description.text.trim(),
          'priority': priority,
          'dueDate':
              '${due.year.toString().padLeft(4, '0')}-${due.month.toString().padLeft(2, '0')}-${due.day.toString().padLeft(2, '0')}',
          'categoryId': category,
        },
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.task == null ? 'Nouvelle tâche' : 'Modifier la tâche'),
    ),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Un objectif clair,\nun premier pas.',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 28),
          TextFormField(
            controller: title,
            maxLength: 160,
            decoration: const InputDecoration(labelText: 'Titre de la tâche'),
            validator: (v) => v!.trim().isEmpty ? 'Titre requis' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: description,
            maxLength: 4000,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Description (facultatif)',
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: priority,
            decoration: const InputDecoration(labelText: 'Priorité'),
            items: priorities.entries
                .map(
                  (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                )
                .toList(),
            onChanged: (v) => setState(() => priority = v!),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            initialValue: category ?? '',
            decoration: const InputDecoration(labelText: 'Catégorie'),
            items: [
              const DropdownMenuItem(value: '', child: Text('Sans catégorie')),
              ...widget.categories.map(
                (c) => DropdownMenuItem<String>(
                  value: c['id'],
                  child: Text(c['name']),
                ),
              ),
            ],
            onChanged: (v) => setState(() => category = v == '' ? null : v),
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_outlined),
              title: const Text('Date d’échéance'),
              subtitle: Text(dateLabel(due.toIso8601String())),
              trailing: const Icon(Icons.edit_calendar_outlined),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: due,
                  firstDate: due.isBefore(DateTime(2000))
                      ? due
                      : DateTime(2000),
                  lastDate: due.isAfter(DateTime(2100)) ? due : DateTime(2100),
                );
                if (d != null && mounted) setState(() => due = d);
              },
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: busy ? null : save,
            icon: const Icon(Icons.check),
            label: Text(busy ? 'Enregistrement…' : 'Enregistrer la tâche'),
          ),
        ],
      ),
    ),
  );
}

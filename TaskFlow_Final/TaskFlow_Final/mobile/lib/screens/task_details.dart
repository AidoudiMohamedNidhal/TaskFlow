import 'package:flutter/material.dart';
import '../services/api.dart';
import '../services/reminders.dart';
import 'task_editor.dart';

class TaskDetails extends StatefulWidget {
  final Api api;
  final String id;
  final List<Map<String, dynamic>> categories;
  const TaskDetails({
    super.key,
    required this.api,
    required this.id,
    required this.categories,
  });
  @override
  State<TaskDetails> createState() => _TaskDetailsState();
}

class _TaskDetailsState extends State<TaskDetails> {
  Map<String, dynamic>? task;
  String? error, soapError, urgency, days, progress;
  bool busy = false, loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  void message(Object text) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(text.toString())));
    }
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
      soapError = null;
      urgency = null;
      days = null;
      progress = null;
    });
    try {
      final t = Map<String, dynamic>.from(
        await widget.api.request('GET', '/taches/${widget.id}'),
      );
      if (!mounted) return;
      setState(() => task = t);
      try {
        final subs = t['subtasks'] as List;
        final values = await Future.wait([
          widget.api.soap('joursRestants', {'dateEcheance': t['dueDate']}),
          widget.api.soap('niveauUrgence', {
            'priorite': t['priority'],
            'dateEcheance': t['dueDate'],
          }),
          widget.api.soap('calculerProgression', {
            'totalSousTaches': subs.length,
            'sousTachesTerminees': subs
                .where((s) => s['completed'] == true)
                .length,
          }),
        ]);
        if (mounted) {
          setState(() {
            days = values[0];
            urgency = values[1];
            progress = values[2];
          });
        }
      } catch (e) {
        if (mounted) setState(() => soapError = e.toString());
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> action(Future<void> Function() work) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await work();
    } catch (e) {
      message(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> subtask() async {
    final input = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Nouvelle sous-tâche'),
        content: TextField(
          controller: input,
          maxLength: 160,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Étape à réaliser'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (input.text.trim().isNotEmpty) {
                Navigator.pop(c, input.text.trim());
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
    if (value != null) {
      await action(() async {
        await widget.api.request('POST', '/taches/${widget.id}/sous-taches', {
          'title': value,
        });
        await load();
      });
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    input.dispose();
  }

  Future<void> reminder() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(2100),
    );
    if (d == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
    );
    if (time == null || !mounted) return;
    final when = DateTime(d.year, d.month, d.day, time.hour, time.minute);
    if (!when.isAfter(DateTime.now())) {
      message('Choisissez une heure future.');
      return;
    }
    await action(() async {
      final ok = await Reminders.schedule(widget.id, task!['title'], when);
      message(
        ok
            ? 'Rappel programmé le ${dateLabel(when.toIso8601String())} à ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} (heure approximative Android).'
            : 'Autorisez les notifications dans les paramètres Android.',
      );
    });
  }

  Future<void> delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Supprimer cette tâche ?'),
        content: const Text('Cette action supprime aussi ses sous-tâches.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (yes == true) {
      await action(() async {
        await widget.api.request('DELETE', '/taches/${widget.id}');
        await Reminders.cancel(widget.id);
        if (mounted) Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Détail de la tâche'),
      actions: [
        IconButton(
          onPressed: busy || task == null
              ? null
              : () async {
                  final saved = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TaskEditor(
                        api: widget.api,
                        categories: widget.categories,
                        task: task,
                      ),
                    ),
                  );
                  if (saved == true) {
                    await Reminders.cancel(widget.id);
                    await load();
                  }
                },
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          onPressed: busy || task == null ? null : delete,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(error!),
                FilledButton(onPressed: load, child: const Text('Réessayer')),
              ],
            ),
          )
        : ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                task!['title'],
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${priorities[task!['priority']]} · ${dateLabel(task!['dueDate'])}',
              ),
              const SizedBox(height: 16),
              if ((task!['description'] as String).isNotEmpty)
                Text(task!['description']),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Planification',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      if (soapError != null) ...[
                        Text(
                          soapError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        TextButton(
                          onPressed: load,
                          child: const Text('Réessayer'),
                        ),
                      ] else ...[
                        Text(urgency ?? ''),
                        Text('$days jour(s) restant(s)'),
                        const SizedBox(height: 16),
                        LinearProgressIndicator(
                          value: (int.tryParse(progress ?? '0') ?? 0) / 100,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        const SizedBox(height: 8),
                        Text('$progress % des sous-tâches terminées'),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Sous-tâches',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: busy ? null : subtask,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              if ((task!['subtasks'] as List).isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Divisez votre objectif en petites étapes.'),
                ),
              ...(task!['subtasks'] as List).map(
                (s) => CheckboxListTile(
                  value: s['completed'],
                  onChanged: busy
                      ? null
                      : (v) => action(() async {
                          await widget.api.request(
                            'PATCH',
                            '/taches/${widget.id}/sous-taches/${s['id']}',
                            {'completed': v},
                          );
                          await load();
                        }),
                  title: Text(s['title']),
                  secondary: IconButton(
                    onPressed: busy
                        ? null
                        : () => action(() async {
                            await widget.api.request(
                              'DELETE',
                              '/taches/${widget.id}/sous-taches/${s['id']}',
                            );
                            await load();
                          }),
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: busy
                    ? null
                    : () => action(() async {
                        final done = !(task!['completed'] as bool);
                        await widget.api.request(
                          'PATCH',
                          '/taches/${widget.id}',
                          {'completed': done},
                        );
                        if (done) await Reminders.cancel(widget.id);
                        await load();
                      }),
                icon: Icon(task!['completed'] ? Icons.undo : Icons.check),
                label: Text(
                  task!['completed']
                      ? 'Rouvrir la tâche'
                      : 'Marquer comme terminée',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: busy || task!['completed'] ? null : reminder,
                icon: const Icon(Icons.notifications_outlined),
                label: const Text('Programmer un rappel'),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => action(() async {
                        await Reminders.cancel(widget.id);
                        message('Rappel annulé');
                      }),
                child: const Text('Annuler le rappel'),
              ),
            ],
          ),
  );
}

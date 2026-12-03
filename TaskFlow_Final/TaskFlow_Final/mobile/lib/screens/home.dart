import 'package:flutter/material.dart';
import '../services/api.dart';
import '../services/reminders.dart';
import 'task_editor.dart';
import 'task_details.dart';

class HomeScreen extends StatefulWidget {
  final Api api;
  final Map<String, dynamic> user;
  final bool dark;
  final VoidCallback onTheme;
  final Future<void> Function() onLogout;
  const HomeScreen({
    super.key,
    required this.api,
    required this.user,
    required this.dark,
    required this.onTheme,
    required this.onLogout,
  });
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> tasks = [], categories = [];
  Map<String, dynamic> stats = {};
  int page = 0, revision = 0;
  bool loading = true;
  String? error;
  String query = '', status = '', priority = '', category = '';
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
    final current = ++revision;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final params = Uri(
        queryParameters: {
          'q': query,
          'statut': status,
          'priorite': priority,
          'categorie': category,
        },
      ).query;
      final data = await Future.wait([
        widget.api.request('GET', '/taches?$params'),
        widget.api.request('GET', '/categories'),
        widget.api.request('GET', '/dashboard'),
      ]);
      if (!mounted || current != revision) return;
      setState(() {
        tasks = List<Map<String, dynamic>>.from(data[0]);
        categories = List<Map<String, dynamic>>.from(data[1]);
        stats = Map<String, dynamic>.from(data[2]);
      });
    } catch (e) {
      if (mounted && current == revision) setState(() => error = e.toString());
    } finally {
      if (mounted && current == revision) setState(() => loading = false);
    }
  }

  Future<void> editor([Map<String, dynamic>? task]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            TaskEditor(api: widget.api, categories: categories, task: task),
      ),
    );
    if (saved == true) {
      if (task != null) await Reminders.cancel(task['id']);
      await load();
    }
  }

  Future<void> details(Map<String, dynamic> task) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskDetails(
          api: widget.api,
          id: task['id'],
          categories: categories,
        ),
      ),
    );
    if (mounted) await load();
  }

  Future<void> toggle(Map<String, dynamic> task) async {
    try {
      final done = !(task['completed'] as bool);
      await widget.api.request('PATCH', '/taches/${task['id']}', {
        'completed': done,
      });
      if (done) await Reminders.cancel(task['id']);
      await load();
    } catch (e) {
      message(e);
    }
  }

  Future<void> categoryDialog([Map<String, dynamic>? item]) async {
    final input = TextEditingController(text: item?['name']);
    final value = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(
          item == null ? 'Nouvelle catégorie' : 'Renommer la catégorie',
        ),
        content: TextField(
          controller: input,
          maxLength: 80,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nom'),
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
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (value != null) {
      try {
        await widget.api.request(
          item == null ? 'POST' : 'PUT',
          item == null ? '/categories' : '/categories/${item['id']}',
          {'name': value},
        );
        await load();
      } catch (e) {
        message(e);
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    input.dispose();
  }

  Future<void> removeCategory(Map<String, dynamic> item) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Supprimer cette catégorie ?'),
        content: const Text('Les tâches seront conservées sans catégorie.'),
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
      try {
        await widget.api.request('DELETE', '/categories/${item['id']}');
        if (category == item['id']) category = '';
        await load();
      } catch (e) {
        message(e);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'TaskFlow',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      actions: [
        IconButton(
          onPressed: widget.onTheme,
          icon: Icon(
            widget.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
        IconButton(
          onPressed: load,
          icon: const Icon(Icons.refresh),
          tooltip: 'Actualiser',
        ),
        IconButton(
          onPressed: widget.onLogout,
          icon: const Icon(Icons.logout),
          tooltip: 'Déconnexion',
        ),
      ],
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 48),
                  const SizedBox(height: 16),
                  Text(error!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: load, child: const Text('Réessayer')),
                  TextButton(
                    onPressed: widget.onLogout,
                    child: const Text('Revenir à la connexion'),
                  ),
                ],
              ),
            ),
          )
        : RefreshIndicator(
            onRefresh: load,
            child: page == 0
                ? dashboard()
                : page == 1
                ? taskList()
                : categoryList(),
          ),
    floatingActionButton: error != null || loading
        ? null
        : FloatingActionButton.extended(
            onPressed: page == 2 ? () => categoryDialog() : () => editor(),
            icon: const Icon(Icons.add),
            label: Text(page == 2 ? 'Catégorie' : 'Nouvelle tâche'),
          ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: page,
      onDestinationSelected: (i) => setState(() => page = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.space_dashboard_outlined),
          selectedIcon: Icon(Icons.space_dashboard),
          label: 'Vue d’ensemble',
        ),
        NavigationDestination(
          icon: Icon(Icons.checklist_rounded),
          label: 'Mes tâches',
        ),
        NavigationDestination(
          icon: Icon(Icons.folder_outlined),
          selectedIcon: Icon(Icons.folder),
          label: 'Catégories',
        ),
      ],
    ),
  );
  Widget dashboard() => ListView(
    padding: const EdgeInsets.fromLTRB(22, 12, 22, 100),
    children: [
      Text(
        'Bonjour ${widget.user['name']} 👋',
        style: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 6),
      const Text('Faites de la place à ce qui compte.'),
      const SizedBox(height: 24),
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xff635bff), Color(0xff8d69f0)],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'VOTRE PROGRESSION',
              style: TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${stats['progress'] ?? 0} %',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 44,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (stats['progress'] ?? 0) / 100,
              color: Colors.white,
              backgroundColor: Colors.white24,
              borderRadius: BorderRadius.circular(10),
              minHeight: 8,
            ),
            const SizedBox(height: 12),
            Text(
              '${stats['completed'] ?? 0} tâche(s) terminée(s) sur ${stats['total'] ?? 0}',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Row(
        children: [
          Expanded(
            child: metric(
              'À faire',
              stats['pending'] ?? 0,
              Icons.pending_actions,
              const Color(0xff635bff),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: metric(
              'En retard',
              stats['overdue'] ?? 0,
              Icons.schedule,
              const Color(0xffe37353),
            ),
          ),
        ],
      ),
      const SizedBox(height: 26),
      Row(
        children: [
          Expanded(
            child: Text(
              'À votre attention',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          TextButton(
            onPressed: () => setState(() => page = 1),
            child: const Text('Tout voir'),
          ),
        ],
      ),
      const Padding(
        padding: EdgeInsets.only(bottom: 14),
        child: Text('Classement selon le délai et la priorité.'),
      ),
      if (tasks.where((t) => t['completed'] == false).isEmpty)
        empty('Tout est à jour', 'Ajoutez votre prochain objectif.'),
      ...tasks.where((t) => t['completed'] == false).take(4).map(taskCard),
      const SizedBox(height: 18),
      const Card(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Text(
            'Comment fonctionne le classement ?\nRetard : +100 · Aujourd’hui : +80 · Sous 2 jours : +60 · Sous 7 jours : +30\nPriorité haute : +30 · Moyenne : +20 · Basse : +10',
          ),
        ),
      ),
    ],
  );
  Widget metric(String label, Object value, IconData icon, Color color) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 12),
          Text(
            '$value',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(label),
        ],
      ),
    ),
  );
  Widget empty(String title, String subtitle) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 36),
    child: Column(
      children: [
        Icon(
          Icons.task_alt,
          size: 54,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(subtitle, textAlign: TextAlign.center),
      ],
    ),
  );
  Widget taskList() => ListView(
    padding: const EdgeInsets.fromLTRB(22, 12, 22, 100),
    children: [
      Text(
        'Mes tâches',
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 18),
      TextFormField(
        initialValue: query,
        decoration: const InputDecoration(
          hintText: 'Rechercher puis valider',
          prefixIcon: Icon(Icons.search),
        ),
        onFieldSubmitted: (v) {
          query = v;
          load();
        },
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final e in {
            '': 'Toutes',
            'TODO': 'À faire',
            'DONE': 'Terminées',
            'OVERDUE': 'En retard',
          }.entries)
            ChoiceChip(
              label: Text(e.value),
              selected: status == e.key,
              onSelected: (_) {
                status = e.key;
                load();
              },
            ),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: priority,
              decoration: const InputDecoration(labelText: 'Priorité'),
              items: [
                const DropdownMenuItem(value: '', child: Text('Toutes')),
                ...priorities.entries.map(
                  (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                ),
              ],
              onChanged: (v) {
                priority = v!;
                load();
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: category,
              decoration: const InputDecoration(labelText: 'Catégorie'),
              isExpanded: true,
              items: [
                const DropdownMenuItem(value: '', child: Text('Toutes')),
                ...categories.map(
                  (c) => DropdownMenuItem<String>(
                    value: c['id'],
                    child: Text(c['name'], overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
              onChanged: (v) {
                category = v!;
                load();
              },
            ),
          ),
        ],
      ),
      const SizedBox(height: 20),
      Text('${tasks.length} résultat(s)'),
      const SizedBox(height: 12),
      if (tasks.isEmpty)
        empty('Aucune tâche', 'Ajoutez une tâche ou modifiez les filtres.'),
      ...tasks.map(taskCard),
    ],
  );
  Widget taskCard(Map<String, dynamic> t) {
    final color = t['priority'] == 'HIGH'
        ? const Color(0xffd65858)
        : t['priority'] == 'MEDIUM'
        ? const Color(0xffbb801c)
        : const Color(0xff269b82);
    final cat = categories.where((c) => c['id'] == t['categoryId']).firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => details(t),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(value: t['completed'], onChanged: (_) => toggle(t)),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t['title'],
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              decoration: t['completed']
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          Text(
                            priorities[t['priority']]!,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(dateLabel(t['dueDate'])),
                          if (cat != null) Text(cat['name']),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget categoryList() => ListView(
    padding: const EdgeInsets.fromLTRB(22, 12, 22, 100),
    children: [
      Text(
        'Vos catégories',
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      const Text('Un espace pour chaque domaine de votre vie.'),
      const SizedBox(height: 24),
      if (categories.isEmpty)
        empty('Organisez vos projets', 'Créez Études, Travail ou Personnel.'),
      ...categories.map(
        (c) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const Icon(Icons.folder_outlined),
              title: Text(c['name']),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => categoryDialog(c),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    onPressed: () => removeCategory(c),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

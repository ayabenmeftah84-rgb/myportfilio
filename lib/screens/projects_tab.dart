import 'package:flutter/material.dart';
import '../db/database.dart';
import '../models/models.dart';
import 'project_detail.dart';
import 'project_form.dart';
import 'widgets.dart';

class ProjectsTab extends StatefulWidget {
  final int studentId;
  final ValueNotifier<int> refresh;
  const ProjectsTab({super.key, required this.studentId, required this.refresh});
  @override
  State<ProjectsTab> createState() => _ProjectsTabState();
}

class _ProjectsTabState extends State<ProjectsTab> {
  List<Project> items = [];
  bool loading = true;
  String query = '';
  String status = 'Tous';
  final search = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.refresh.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_load);
    search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final r = await AppDatabase.instance.projects(widget.studentId);
    if (mounted) {
      setState(() {
        items = r;
        loading = false;
      });
    }
  }

  Future<void> _add() async {
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ProjectForm(studentId: widget.studentId)));
    _load();
  }

  // Recherche dans le titre, la description et les technologies
  List<Project> get _filtered {
    final q = query.trim().toLowerCase();
    return items
        .where((p) => status == 'Tous' || p.status == status)
        .where((p) =>
            p.title.toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q) ||
            p.techs.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return Scaffold(
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: TextField(
                    controller: search,
                    onChanged: (v) => setState(() => query = v),
                    decoration: const InputDecoration(
                      hintText: 'Rechercher un projet ou une technologie',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: ['Tous', 'En cours', 'Terminé']
                      .map((v) => ChoiceChip(
                            label: Text(v),
                            selected: status == v,
                            onSelected: (_) => setState(() => status = v),
                          ))
                      .toList(),
                ),
                Expanded(
                  child: list.isEmpty
                      ? EmptyState(
                          icon: Icons.work_outline,
                          text: items.isEmpty
                              ? 'Aucun projet. Appuyez sur +'
                              : 'Aucun résultat')
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 90),
                          itemCount: list.length,
                          itemBuilder: (c, i) {
                            final p = list[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              child: ListTile(
                                title: Text(p.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('${p.status} · ${p.description}',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis),
                                      Wrap(
                                          spacing: 6,
                                          children: p.techList
                                              .map((t) => ActionChip(
                                                    label: Text(t),
                                                    onPressed: () => setState(() {
                                                      search.text = t;
                                                      query = t;
                                                    }),
                                                  ))
                                              .toList()),
                                    ]),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () async {
                                  await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              ProjectDetail(project: p)));
                                  _load();
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
          heroTag: 'projects_fab',
          onPressed: _add,
          child: const Icon(Icons.add)),
    );
  }
}

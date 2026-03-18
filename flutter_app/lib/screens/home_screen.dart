import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_app/models/task.dart';
import 'package:task_app/models/category.dart';
import 'package:task_app/services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Task>> _tasksFuture;
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _updatingTaskIds = <int>{};
  List<Category> _categories = const [];
  String? _statusFilter;
  int? _categoryFilterId;

  @override
  void initState() {
    super.initState();
    _tasksFuture = _fetchTasks();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final api = Provider.of<ApiService>(context, listen: false);
      final categories = await api.getCategories();
      if (!mounted) return;

      setState(() {
        _categories = categories;
      });
    } catch (_) {
      // Keep the screen usable even if categories temporarily fail.
    }
  }

  Future<List<Task>> _fetchTasks() {
    final api = Provider.of<ApiService>(context, listen: false);
    return api.getTasks(
      search: _searchController.text,
      status: _statusFilter,
      categoryId: _categoryFilterId,
    );
  }

  void _refreshTasks() {
    setState(() {
      _tasksFuture = _fetchTasks();
    });
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _statusFilter = null;
      _categoryFilterId = null;
      _tasksFuture = _fetchTasks();
    });
  }

  Future<void> _toggleTaskStatus(Task task) async {
    final api = Provider.of<ApiService>(context, listen: false);
    final String nextStatus = task.status == 'completed' ? 'pending' : 'completed';

    setState(() {
      _updatingTaskIds.add(task.id);
    });

    try {
      await api.updateTaskStatus(task.id, nextStatus);
      _refreshTasks();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _updatingTaskIds.remove(task.id);
        });
      }
    }
  }

  void _showAddTaskDialog() async {
    final api = Provider.of<ApiService>(context, listen: false);
    final categories = _categories.isNotEmpty ? _categories : await api.getCategories();

    if (!mounted) return;

    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Geen categorieen gevonden. Seed eerst categories in de API.')),
      );
      return;
    }

    final titleController = TextEditingController();
    final descController = TextEditingController();
    int? selectedCategoryId = categories.isNotEmpty ? categories[0].id : null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nieuwe Taak'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Titel')),
            TextField(controller: descController, decoration: const InputDecoration(labelText: 'Beschrijving')),
            DropdownButtonFormField<int>(
              initialValue: selectedCategoryId,
              items: categories
                  .map<DropdownMenuItem<int>>((Category c) => DropdownMenuItem<int>(
                        value: c.id,
                        child: Text(c.name),
                      ))
                  .toList(),
              onChanged: (v) => selectedCategoryId = v,
              decoration: const InputDecoration(labelText: 'Categorie'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuleren')),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isNotEmpty && selectedCategoryId != null) {
                try {
                  await api.createTask(titleController.text, descController.text, selectedCategoryId!);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  _refreshTasks();
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              }
            },
            child: const Text('Toevoegen'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mijn Taken'),
        actions: [
          IconButton(onPressed: () => Provider.of<ApiService>(context, listen: false).logout(), icon: const Icon(Icons.logout)),
        ],
      ),
      body: FutureBuilder<List<Task>>(
        future: _tasksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Fout: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Geen taken gevonden.'),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _showAddTaskDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Maak je eerste taak'),
                    ),
                  ],
                ),
              ),
            );
          }

          final tasks = snapshot.data!;
          final completed = tasks.where((t) => t.status == 'completed').length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0E7490), Color(0xFF155E75)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Vandaag in beeld',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${tasks.length} taken, $completed afgerond',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Zoek op titel...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    onPressed: _refreshTasks,
                    icon: const Icon(Icons.tune),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onSubmitted: (_) => _refreshTasks(),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Alle statussen'),
                    selected: _statusFilter == null,
                    onSelected: (_) {
                      setState(() => _statusFilter = null);
                      _refreshTasks();
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Pending'),
                    selected: _statusFilter == 'pending',
                    onSelected: (_) {
                      setState(() => _statusFilter = 'pending');
                      _refreshTasks();
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Completed'),
                    selected: _statusFilter == 'completed',
                    onSelected: (_) {
                      setState(() => _statusFilter = 'completed');
                      _refreshTasks();
                    },
                  ),
                  OutlinedButton.icon(
                    onPressed: _clearFilters,
                    icon: const Icon(Icons.clear, size: 18),
                    label: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int?>(
                initialValue: _categoryFilterId,
                items: <DropdownMenuItem<int?>>[
                  const DropdownMenuItem<int?>(value: null, child: Text('Alle categorieen')),
                  ..._categories.map(
                    (c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(c.name),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _categoryFilterId = value);
                  _refreshTasks();
                },
                decoration: InputDecoration(
                  labelText: 'Filter op categorie',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              ...tasks.map((task) {
                final isUpdating = _updatingTaskIds.contains(task.id);
                final isDone = task.status == 'completed';

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('${task.description ?? "Geen beschrijving"} • ${task.category?.name ?? "Geen categorie"}'),
                    ),
                    leading: isUpdating
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : IconButton(
                            onPressed: () => _toggleTaskStatus(task),
                            icon: Icon(
                              isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                              color: isDone ? Colors.green : null,
                            ),
                            tooltip: isDone ? 'Markeer als pending' : 'Markeer als completed',
                          ),
                    trailing: Chip(
                      label: Text(isDone ? 'completed' : 'pending'),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}

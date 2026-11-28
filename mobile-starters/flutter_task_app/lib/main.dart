// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() {
  runApp(const TaskStudioApp());
}

class TaskStudioApp extends StatelessWidget {
  const TaskStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F5FB),
      ),
      home: const TaskHomePage(),
    );
  }
}

class TaskItem {
  TaskItem({required this.id, required this.title, this.isDone = false});

  final int id;
  final String title;
  bool isDone;
}

enum TaskFilter { all, active, completed }

class TaskHomePage extends StatefulWidget {
  const TaskHomePage({super.key});

  @override
  State<TaskHomePage> createState() => _TaskHomePageState();
}

class _TaskHomePageState extends State<TaskHomePage> {
  final List<TaskItem> _tasks = [
    TaskItem(id: 1, title: 'Plan the next app feature'),
    TaskItem(id: 2, title: 'Review the project interface'),
    TaskItem(id: 3, title: 'Write a short project update', isDone: true),
  ];

  TaskFilter _filter = TaskFilter.all;
  int _nextId = 4;

  int get _completedCount => _tasks.where((task) => task.isDone).length;
  int get _activeCount => _tasks.length - _completedCount;

  List<TaskItem> get _visibleTasks {
    switch (_filter) {
      case TaskFilter.active:
        return _tasks.where((task) => !task.isDone).toList();
      case TaskFilter.completed:
        return _tasks.where((task) => task.isDone).toList();
      case TaskFilter.all:
        return List.unmodifiable(_tasks);
    }
  }

  Future<void> _showAddTaskDialog() async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => const _AddTaskDialog(),
    );

    final cleanTitle = title?.trim() ?? '';
    if (cleanTitle.isEmpty || !mounted) return;

    setState(() {
      _tasks.insert(0, TaskItem(id: _nextId++, title: cleanTitle));
      _filter = TaskFilter.all;
    });
  }

  void _toggleTask(TaskItem task, bool value) {
    setState(() => task.isDone = value);
  }

  void _deleteTask(TaskItem task) {
    setState(() => _tasks.removeWhere((item) => item.id == task.id));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task deleted')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _tasks.isEmpty ? 0.0 : _completedCount / _tasks.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Task Studio',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Add task',
            onPressed: _showAddTaskDialog,
            icon: const Icon(Icons.add_circle_outline),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskDialog,
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            _WelcomeCard(
              activeCount: _activeCount,
              progress: progress,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'All tasks',
                    value: _tasks.length.toString(),
                    icon: Icons.checklist_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Completed',
                    value: _completedCount.toString(),
                    icon: Icons.task_alt_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            Text(
              'Your tasks',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _filter == TaskFilter.all,
                  onSelected: () => setState(() => _filter = TaskFilter.all),
                ),
                _FilterChip(
                  label: 'Active',
                  selected: _filter == TaskFilter.active,
                  onSelected: () => setState(() => _filter = TaskFilter.active),
                ),
                _FilterChip(
                  label: 'Completed',
                  selected: _filter == TaskFilter.completed,
                  onSelected: () =>
                      setState(() => _filter = TaskFilter.completed),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_visibleTasks.isEmpty)
              const _EmptyState()
            else
              ..._visibleTasks.map(
                (task) => _TaskTile(
                  task: task,
                  onChanged: (value) => _toggleTask(task, value),
                  onDelete: () => _deleteTask(task),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


class _AddTaskDialog extends StatefulWidget {
  const _AddTaskDialog();

  @override
  State<_AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<_AddTaskDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a task'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 100,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'What needs to get done?',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Add task'),
        ),
      ],
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({
    required this.activeCount,
    required this.progress,
  });

  final int activeCount;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6750A4), Color(0xFF8D79C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MAKE TODAY COUNT',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white70,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            activeCount == 0
                ? 'You are all caught up.'
                : '$activeCount tasks to go.',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: Colors.white24,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(progress * 100).round()}% completed',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAE6F1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.onChanged,
    required this.onDelete,
  });

  final TaskItem task;
  final ValueChanged<bool> onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFEAE6F1)),
      ),
      child: CheckboxListTile(
        value: task.isDone,
        onChanged: (value) => onChanged(value ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: task.isDone ? TextDecoration.lineThrough : null,
            color: task.isDone ? Colors.black45 : Colors.black87,
          ),
        ),
        secondary: IconButton(
          tooltip: 'Delete ${task.title}',
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(Icons.inbox_outlined, size: 40, color: Colors.black38),
          SizedBox(height: 10),
          Text('Nothing to show here'),
          SizedBox(height: 4),
          Text(
            'Add a task or choose another filter.',
            style: TextStyle(color: Colors.black54),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

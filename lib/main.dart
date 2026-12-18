import 'package:material_ui/material_ui.dart';

void main() => runApp(const TodoApp());

// ---------------------------------------------------------------------------
// Model & in-memory store
// ---------------------------------------------------------------------------
class Todo {
  Todo({
    required this.id,
    required this.title,
    this.note = '',
    this.dueDate,
    this.done = false,
  });

  final String id;
  String title;
  String note;
  DateTime? dueDate;
  bool done;
}

class TodoStore extends ChangeNotifier {
  final List<Todo> _todos = [];
  int _nextId = 1;

  List<Todo> get todos => List.unmodifiable(_todos);

  Todo? byId(String id) {
    for (final todo in _todos) {
      if (todo.id == id) return todo;
    }
    return null;
  }

  void add({required String title, String note = '', DateTime? dueDate}) {
    _todos.insert(
      0,
      Todo(id: '${_nextId++}', title: title, note: note, dueDate: dueDate),
    );
    notifyListeners();
  }

  void update(
    Todo todo, {
    required String title,
    required String note,
    required DateTime? dueDate,
  }) {
    todo.title = title;
    todo.note = note;
    todo.dueDate = dueDate;
    notifyListeners();
  }

  void toggleDone(Todo todo) {
    todo.done = !todo.done;
    notifyListeners();
  }

  /// Removes the todo and returns the index it was at (used for undo).
  int remove(Todo todo) {
    final index = _todos.indexOf(todo);
    _todos.remove(todo);
    notifyListeners();
    return index;
  }

  void restore(Todo todo, int index) {
    _todos.insert(index > _todos.length ? _todos.length : index, todo);
    notifyListeners();
  }
}

/// Single app-wide store (fine for a small demo app).
final TodoStore store = TodoStore();

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------
String formatDate(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}

/// Deletes a todo and shows a snackbar that lets the user undo it.
void deleteWithUndo(BuildContext context, Todo todo) {
  final messenger = ScaffoldMessenger.of(context);
  final index = store.remove(todo);
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text('Deleted "${todo.title}"'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () => store.restore(todo, index),
        ),
      ),
    );
}

// ---------------------------------------------------------------------------
// App & routing:  /  ,  /todo/new  ,  /todo/:id
// ---------------------------------------------------------------------------
class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final segments = Uri.parse(settings.name ?? '/').pathSegments;

    // "/"
    if (segments.isEmpty) {
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => const TodoListScreen(),
      );
    }

    // "/todo/new" and "/todo/:id"
    if (segments.length == 2 && segments[0] == 'todo') {
      final id = segments[1] == 'new' ? null : segments[1];
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => TodoDetailScreen(id: id),
      );
    }

    // anything else
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Todo')),
        body: const Center(child: Text('Page not found')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      initialRoute: '/',
      onGenerateRoute: _onGenerateRoute,
    );
  }
}

// ---------------------------------------------------------------------------
// Screen 1: Todo List  ("/")
// ---------------------------------------------------------------------------
class TodoListScreen extends StatelessWidget {
  const TodoListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Todos')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final todos = store.todos;

          if (todos.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No todos yet.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => Navigator.pushNamed(context, '/todo/new'),
                    child: const Text('Add your first todo'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: todos.length,
            itemBuilder: (context, index) {
              final todo = todos[index];
              return ListTile(
                leading: Checkbox(
                  value: todo.done,
                  onChanged: (_) => store.toggleDone(todo),
                ),
                title: Text(
                  todo.title,
                  style: TextStyle(
                    decoration: todo.done ? TextDecoration.lineThrough : null,
                    color: todo.done ? Colors.grey : null,
                  ),
                ),
                subtitle: todo.dueDate == null
                    ? null
                    : Text('Due ${formatDate(todo.dueDate!)}'),
                onTap: () => Navigator.pushNamed(context, '/todo/${todo.id}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete',
                  onPressed: () => deleteWithUndo(context, todo),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/todo/new'),
        tooltip: 'Add todo',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Screen 2: Todo Detail  ("/todo/:id" and "/todo/new")
// ---------------------------------------------------------------------------
class TodoDetailScreen extends StatefulWidget {
  const TodoDetailScreen({super.key, this.id});

  /// null means "new todo".
  final String? id;

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  late final Todo? _todo;
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  DateTime? _dueDate;

  bool get _isNew => widget.id == null;
  bool get _notFound => !_isNew && _todo == null;
  bool get _canSave => _titleController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _todo = widget.id == null ? null : store.byId(widget.id!);
    _titleController = TextEditingController(text: _todo?.title ?? '');
    _noteController = TextEditingController(text: _todo?.note ?? '');
    _dueDate = _todo?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _save() {
    final title = _titleController.text.trim();
    final note = _noteController.text.trim();

    if (_isNew) {
      store.add(title: title, note: note, dueDate: _dueDate);
    } else {
      store.update(_todo!, title: title, note: note, dueDate: _dueDate);
    }
    Navigator.pop(context);
  }

  void _delete() {
    deleteWithUndo(context, _todo!);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_notFound) {
      return Scaffold(
        appBar: AppBar(title: const Text('Todo')),
        body: const Center(child: Text('Todo not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? 'New Todo' : 'Edit Todo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titleController,
            autofocus: _isNew,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}), // re-evaluate Save enabled state
            decoration: const InputDecoration(
              labelText: 'Title (required)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _dueDate == null
                        ? 'Set due date'
                        : 'Due ${formatDate(_dueDate!)}',
                  ),
                ),
              ),
              if (_dueDate != null)
                IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear due date',
                  onPressed: () => setState(() => _dueDate = null),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _canSave ? _save : null, // disabled while title empty
            child: const Text('Save'),
          ),
          if (!_isNew) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
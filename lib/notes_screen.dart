import 'package:flutter/material.dart';
import 'package:notes_app/login_screen.dart';
import 'package:provider/provider.dart';
import 'auth_provider.dart';
import 'notes_provider.dart';
import 'note_model.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isCreatingNote = false;
  Note? _editingNote; // To track which note is being edited

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotesProvider>().loadNotes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Notes'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<AuthProvider>().signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _isCreatingNote || _editingNote != null
          ? _buildNoteForm()
          : Consumer<NotesProvider>(
              builder: (context, notesProvider, child) {
                if (notesProvider.notes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('No notes yet. Create your first note!'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _isCreatingNote = true;
                            });
                          },
                          child: const Text('Create Note'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: notesProvider.notes.length,
                  itemBuilder: (context, index) {
                    final note = notesProvider.notes[index];
                    return Card(
                      margin: const EdgeInsets.all(8.0),
                      child: ListTile(
                        title: Text(note.title),
                        subtitle: Text(note.content),
                        trailing: Text(
                          '${note.createdAt.day}/${note.createdAt.month}/${note.createdAt.year}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        // Add edit and delete options
                        onLongPress: () {
                          _showEditDeleteDialog(note);
                        },
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: _editingNote == null
          ? FloatingActionButton(
              onPressed: () {
                setState(() {
                  _isCreatingNote = true;
                  _editingNote = null; // Make sure we're not in edit mode
                });
              },
              child: const Icon(Icons.add),
            )
          : null, // Hide FAB when editing
    );
  }

  // Build the form for creating/editing notes
  Widget _buildNoteForm() {
    String title = _editingNote?.title ?? '';
    String content = _editingNote?.content ?? '';

    // Set initial values if editing
    if (_titleController.text.isEmpty && title.isNotEmpty) {
      _titleController.text = title;
    }
    if (_contentController.text.isEmpty && content.isNotEmpty) {
      _contentController.text = content;
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _editingNote != null ? 'Edit Note' : 'Create New Note',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Title',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _contentController,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Content',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _editingNote != null ? _updateNote : _createNote,
                  child: Text(_editingNote != null ? 'Update' : 'Save'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    _resetForm();
                  },
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Create a new note
  void _createNote() async {
    String title = _titleController.text.trim();
    String content = _contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      _showMessage('Please enter both title and content');
      return;
    }

    await context.read<NotesProvider>().createNote(title, content);

    _resetForm();
  }

  // Update an existing note
  void _updateNote() async {
    if (_editingNote == null) return;

    String title = _titleController.text.trim();
    String content = _contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      _showMessage('Please enter both title and content');
      return;
    }

    await context.read<NotesProvider>().updateNote(
      _editingNote!.id,
      title,
      content,
    );

    _resetForm();
  }

  // Delete a note
  void _deleteNote(Note note) async {
    await context.read<NotesProvider>().deleteNote(note.id);
    _showMessage('Note deleted');
  }

  // Show dialog for edit/delete options
  void _showEditDeleteDialog(Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Note Options'),
        content: const Text('What would you like to do with this note?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _startEditingNote(note);
            },
            child: const Text('Edit'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteNote(note);
            },
            child: const Text('Delete'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  // Start editing a note
  void _startEditingNote(Note note) {
    setState(() {
      _editingNote = note;
      _isCreatingNote = false; // Not creating, but editing
    });
  }

  // Reset the form
  void _resetForm() {
    setState(() {
      _isCreatingNote = false;
      _editingNote = null;
    });
    _titleController.clear();
    _contentController.clear();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }
}

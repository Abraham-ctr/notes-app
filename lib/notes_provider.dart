import 'package:flutter/material.dart';
import 'package:notes_app/note_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotesProvider with ChangeNotifier {
  final supabase = Supabase.instance.client;

  List<Note> _notes = [];
  List<Note> get notes => _notes;

  // Load all notes for the current user
  Future<void> loadNotes() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('notes')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      _notes = response.map((note) => Note.fromMap(note)).toList();
      notifyListeners();
    } catch (e) {
      print('Error loading notes: $e');
    }
  }

  // Create a new note
  Future<void> createNote(String title, String content) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('notes')
          .insert({'title': title, 'content': content, 'user_id': user.id})
          .select()
          .single();

      final newNote = Note.fromMap(response);
      _notes.insert(0, newNote);
      notifyListeners();
    } catch (e) {
      print('Error creating note: $e');
    }
  }

  // Update an existing note
  Future<void> updateNote(int id, String title, String content) async {
    try {
      await supabase
          .from('notes')
          .update({'title': title, 'content': content})
          .eq('id', id);

      // Find and update the note in our local list
      final index = _notes.indexWhere((note) => note.id == id);
      if (index != -1) {
        _notes[index] = Note(
          id: _notes[index].id,
          title: title,
          content: content,
          userId: _notes[index].userId,
          createdAt: _notes[index].createdAt,
        );
        notifyListeners();
      }
    } catch (e) {
      print('Error updating note: $e');
    }
  }

  // Delete a note
  Future<void> deleteNote(int id) async {
    try {
      await supabase.from('notes').delete().eq('id', id);

      _notes.removeWhere((note) => note.id == id);
      notifyListeners();
    } catch (e) {
      print('Error deleting note: $e');
    }
  }
}

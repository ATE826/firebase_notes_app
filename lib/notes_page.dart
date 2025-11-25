import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notes_service.dart';

class NotesPage extends StatefulWidget {
  @override
  _NotesPageState createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final NotesService _notesService = NotesService();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController contentController = TextEditingController();

  void _addNoteDialog() {
    titleController.clear();
    contentController.clear();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Создать заметку'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: 'Заголовок'),
            ),
            TextField(
              controller: contentController,
              decoration: InputDecoration(labelText: 'Текст'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await _notesService.addNote(
                titleController.text,
                contentController.text,
              );
              Navigator.pop(context);
            },
            child: Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _editNoteDialog(String id, String title, String content) {
    titleController.text = title;
    contentController.text = content;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Редактировать заметку'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: 'Заголовок'),
            ),
            TextField(
              controller: contentController,
              decoration: InputDecoration(labelText: 'Текст'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await _notesService.updateNote(
                id,
                titleController.text,
                contentController.text,
              );
              Navigator.pop(context);
            },
            child: Text('Обновить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Мои заметки')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNoteDialog,
        child: Icon(Icons.add),
      ),
      body: StreamBuilder(
        stream: _notesService.getNotesStream(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());

          final notes = snapshot.data!.docs;

          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (_, index) {
              final doc = notes[index];
              final data = doc.data() as Map<String, dynamic>;

              return ListTile(
                title: Text(data['title']),
                subtitle: Text(data['content']),
                onTap: () =>
                    _editNoteDialog(doc.id, data['title'], data['content']),
                trailing: IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () => _notesService.deleteNote(doc.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

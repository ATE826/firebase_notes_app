import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotesService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference get notesRef =>
      _db.collection('users').doc(uid).collection('notes');

  Future<void> addNote(String title, String content) async {
    final now = Timestamp.now();
    await notesRef.add({
      'title': title,
      'content': content,
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Stream<QuerySnapshot> getNotesStream() {
    return notesRef.orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> updateNote(String id, String title, String content) async {
    final now = Timestamp.now();
    await notesRef.doc(id).update({
      'title': title,
      'content': content,
      'updatedAt': now,
    });
  }

  Future<void> deleteNote(String id) async {
    await notesRef.doc(id).delete();
  }
}

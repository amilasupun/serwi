// Menu Service - Mahamalage Perera (10968730)
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/menu_item.dart';

class MenuService {
  final _db = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _auth = FirebaseAuth.instance;

  String get _restaurantId => _auth.currentUser!.uid;

  CollectionReference get _menuRef =>
      _db.collection('restaurants').doc(_restaurantId).collection('menu');

  //  Real time stream
  Stream<List<MenuItem>> getMenuStream() {
    return _menuRef
        .orderBy('name')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(
                (d) => MenuItem.fromMap(d.id, d.data() as Map<String, dynamic>),
              )
              .toList(),
        );
  }

  //  Upload image to Firebase Storage
  Future<String> uploadImage(File imageFile) async {
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${imageFile.path.split('/').last}';
    final ref = _storage
        .ref()
        .child('menu_images')
        .child(_restaurantId)
        .child(fileName);

    final metadata = SettableMetadata(contentType: 'image/jpeg');
    final task = await ref.putFile(imageFile, metadata);

    if (task.state != TaskState.success) {
      throw Exception('Image upload failed with state: ${task.state}');
    }

    return await ref.getDownloadURL();
  }

  // CRUD
  Future<void> addItem(MenuItem item) async => await _menuRef.add(item.toMap());

  Future<void> updateItem(MenuItem item) async =>
      await _menuRef.doc(item.id).update(item.toMap());

  Future<void> deleteItem(String id) async => await _menuRef.doc(id).delete();
}

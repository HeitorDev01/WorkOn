import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileRepository {
  final _auth = FirebaseAuth.instance;
  final _storage = FirebaseStorage.instance;
  final _firestore = FirebaseFirestore.instance;

  // Atualiza o nome e a foto
  Future<void> updateProfile({String? name, File? imageFile}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    String? photoUrl = user.photoURL;

    // 1. Se houver imagem, faz upload para o Storage
    if (imageFile != null) {
      final ref = _storage.ref().child('user_photos').child('${user.uid}.jpg');
      await ref.putFile(imageFile);
      photoUrl = await ref.getDownloadURL();
    }

    // 2. Atualiza o perfil no Firebase Auth (para autenticação)
    await user.updateDisplayName(name);
    await user.updatePhotoURL(photoUrl);

    // 3. Atualiza no Firestore (para consulta em orçamentos, etc)
    await _firestore.collection('users').doc(user.uid).set({
      'name': name ?? user.displayName,
      'photoUrl': photoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    
    await user.reload(); // Força o app a ver os novos dados
  }
}
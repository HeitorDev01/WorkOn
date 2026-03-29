import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// O Modelo de Dados do Cliente
class ClientModel {
  String id;
  String name;
  String company;
  String phone;
  String dateOfBirth;
  int servicosPrestados; // Para o futuro Ranking!

  ClientModel({
    required this.id,
    required this.name,
    this.company = '',
    this.phone = '',
    this.dateOfBirth = '',
    this.servicosPrestados = 0,
  });

  factory ClientModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ClientModel(
      id: documentId,
      name: map['name'] ?? '',
      company: map['company'] ?? '',
      phone: map['phone'] ?? '',
      dateOfBirth: map['dateOfBirth'] ?? '',
      servicosPrestados: map['servicosPrestados'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'company': company,
      'phone': phone,
      'dateOfBirth': dateOfBirth,
      'servicosPrestados': servicosPrestados,
      'createdAt': FieldValue.serverTimestamp(), // Guarda a data de criação no sistema
    };
  }
}

// O Gestor do Banco de Dados
class ClientRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference get _userClients {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Utilizador não autenticado!');
    // Salva os clientes dentro da pasta privada do utilizador
    return _firestore.collection('users').doc(user.uid).collection('clients');
  }

  // Adicionar Cliente
  Future<void> addClient(ClientModel client) async {
    await _userClients.add(client.toMap());
  }

  // Ler Clientes em Tempo Real (Ordenados por nome)
  Stream<List<ClientModel>> getClients() {
    return _userClients.orderBy('name').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ClientModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // Atualizar Cliente
  Future<void> updateClient(ClientModel client) async {
    await _userClients.doc(client.id).update(client.toMap());
  }

  // Apagar Cliente
  Future<void> deleteClient(String clientId) async {
    await _userClients.doc(clientId).delete();
  }
}
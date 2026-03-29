import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ------------------------------------------------------------------------
// 1. O NOSSO MODELO (Agora preparado para a Nuvem)
// ------------------------------------------------------------------------
class TaskModel {
  String id;
  String title;
  DateTime date;
  DateTime? time;
  bool isDone;

  TaskModel({
    required this.id,
    required this.title,
    required this.date,
    this.time,
    this.isDone = false,
  });

  // Transforma o que vem do Firestore (Map) num Objeto Flutter
  factory TaskModel.fromMap(Map<String, dynamic> map, String documentId) {
    return TaskModel(
      id: documentId,
      title: map['title'] ?? '',
      // O Firebase guarda datas como "Timestamp", o Flutter usa "DateTime". Fazemos a conversão aqui:
      date: (map['date'] as Timestamp).toDate(),
      time: map['time'] != null ? (map['time'] as Timestamp).toDate() : null,
      isDone: map['isDone'] ?? false,
    );
  }

  // Transforma o Objeto Flutter num Map para o Firestore conseguir ler e guardar
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'date': Timestamp.fromDate(date),
      'time': time != null ? Timestamp.fromDate(time!) : null,
      'isDone': isDone,
    };
  }
}

// ------------------------------------------------------------------------
// 2. O NOSSO MOTOR DE DADOS (Repository)
// ------------------------------------------------------------------------
class TaskRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Atalho inteligente: Pega sempre as tarefas APENAS do utilizador logado
  CollectionReference get _userTasks {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Utilizador não autenticado!');
    
    // Caminho no Firebase: users -> [ID_DO_UTILIZADOR] -> tasks -> [TAREFAS]
    return _firestore.collection('users').doc(user.uid).collection('tasks');
  }

  // ------------------------------------------------------------------------
  // AS 4 AÇÕES PRINCIPAIS (CRUD)
  // ------------------------------------------------------------------------

  // 1. CRIAR TAREFA
  Future<void> addTask(TaskModel task) async {
    // Usamos .add() para o Firebase gerar um ID único e aleatório automaticamente
    await _userTasks.add(task.toMap());
  }

  // 2. LER TAREFAS (Em tempo real - Stream)
  Stream<List<TaskModel>> getTasksForDay(DateTime date) {
    // Definimos o primeiro e o último segundo do dia para filtrar no banco
    final startOfDay = Timestamp.fromDate(DateTime(date.year, date.month, date.day));
    final endOfDay = Timestamp.fromDate(DateTime(date.year, date.month, date.day, 23, 59, 59));

    return _userTasks
        .where('date', isGreaterThanOrEqualTo: startOfDay)
        .where('date', isLessThanOrEqualTo: endOfDay)
        .snapshots() // Isto cria o tal "Tubo" em tempo real
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TaskModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // 3. ATUALIZAR TAREFA (Editar título ou marcar checkbox)
  Future<void> updateTask(TaskModel task) async {
    await _userTasks.doc(task.id).update(task.toMap());
  }

  // 4. EXCLUIR TAREFA
  Future<void> deleteTask(String taskId) async {
    await _userTasks.doc(taskId).delete();
  }
}
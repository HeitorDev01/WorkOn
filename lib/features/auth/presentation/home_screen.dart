import 'dart:async'; // NOVO: Necessário para ouvir a rede continuamente
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart'; // NOVO: O pacote que instalámos
import 'package:workon_dart/clients/clients_screens.dart';
import 'package:workon_dart/profile/profile_screen.dart';
import 'package:workon_dart/quotes/quotes_sceens.dart';
import 'package:workon_dart/task/task_repository.dart';
import '../../auth/data/repositories/auth_repository_impl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthRepositoryImpl _authRepository = AuthRepositoryImpl();
  final TaskRepository _taskRepository = TaskRepository();
  
  final Color azulEscuro = const Color(0xFF0A2540);
  final Color areia = const Color(0xFFE6D5B8);

  final DateTime _hoje = DateTime.now();
  late DateTime _diaSelecionado;
  late List<DateTime> _diasDoCalendario;
  
  final TextEditingController _taskController = TextEditingController();

  final List<String> _meses = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun', 'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'];
  final List<String> _diasDaSemana = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

  // ------------------------------------------------------------------------
  // NOVO: VARIÁVEIS PARA O MODO OFFLINE
  // ------------------------------------------------------------------------
  bool _isOffline = false;
  late StreamSubscription _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _diaSelecionado = DateTime(_hoje.year, _hoje.month, _hoje.day);
    _gerarCarrosselDias(_diaSelecionado);
    _iniciarMonitoramentoDeRede(); // NOVO: Liga o radar de internet
  }

  // NOVO: Função que fica a ouvir se a internet cai ou volta
  void _iniciarMonitoramentoDeRede() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((dynamic result) {
      setState(() {
        // Código robusto de engenharia para lidar com diferentes versões do pacote
        if (result is List<ConnectivityResult>) {
          _isOffline = result.contains(ConnectivityResult.none);
        } else if (result is ConnectivityResult) {
          _isOffline = result == ConnectivityResult.none;
        }
      });
    });
  }

  @override
  void dispose() {
    _taskController.dispose();
    _connectivitySubscription.cancel(); // NOVO: Desliga o radar quando fechamos o app
    super.dispose();
  }

  void _gerarCarrosselDias(DateTime dataBase) {
    _diasDoCalendario = List.generate(15, (index) {
      return dataBase.subtract(const Duration(days: 3)).add(Duration(days: index));
    });
  }

  Future<void> _abrirCalendarioCompleto() async {
    final DateTime? dataEscolhida = await showDatePicker(
      context: context,
      initialDate: _diaSelecionado,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: azulEscuro, onPrimary: areia, onSurface: azulEscuro),
          ),
          child: child!,
        );
      },
    );

    if (dataEscolhida != null && dataEscolhida != _diaSelecionado) {
      setState(() {
        _diaSelecionado = dataEscolhida;
        _gerarCarrosselDias(_diaSelecionado);
      });
    }
  }

  void _abrirPainelTarefa({TaskModel? tarefaExistente}) {
    _taskController.text = tarefaExistente?.title ?? '';
    TimeOfDay? tempoEscolhido = tarefaExistente?.time != null 
        ? TimeOfDay.fromDateTime(tarefaExistente!.time!) : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24, right: 24, top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tarefaExistente == null ? 'Nova Tarefa' : 'Editar Tarefa',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: azulEscuro),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _taskController,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'O que precisa ser feito?',
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: azulEscuro, width: 2)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () async {
                      final TimeOfDay? pickedTime = await showTimePicker(
                        context: context,
                        initialTime: tempoEscolhido ?? TimeOfDay.now(),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.light(primary: azulEscuro, onPrimary: areia, onSurface: azulEscuro),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (pickedTime != null) {
                        setModalState(() => tempoEscolhido = pickedTime);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: azulEscuro.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: azulEscuro.withOpacity(0.1)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.access_time, color: azulEscuro),
                          const SizedBox(width: 8),
                          Text(
                            tempoEscolhido == null ? 'Adicionar Horário' : tempoEscolhido!.format(context),
                            style: TextStyle(color: azulEscuro, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          if (tempoEscolhido != null) ...[
                            const SizedBox(width: 16),
                            GestureDetector(
                              onTap: () => setModalState(() => tempoEscolhido = null),
                              child: const Icon(Icons.close, color: Colors.redAccent, size: 20),
                            )
                          ]
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: areia,
                        foregroundColor: azulEscuro,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                     onPressed: () async {
                      if (_taskController.text.trim().isNotEmpty) {
                        
                        // 1. NOVO: Guardamos a ação de fechar o painel ANTES do 'await'
                        // Isto garante que o Flutter não se perde na memória
                        final fecharPainel = Navigator.of(context);

                        DateTime? horaFinal;
                        if (tempoEscolhido != null) {
                          horaFinal = DateTime(
                            _diaSelecionado.year, _diaSelecionado.month, _diaSelecionado.day,
                            tempoEscolhido!.hour, tempoEscolhido!.minute,
                          );
                        }

                        if (tarefaExistente == null) {
                          await _taskRepository.addTask(
                            TaskModel(id: '', title: _taskController.text.trim(), date: _diaSelecionado, time: horaFinal),
                          );
                        } else {
                          tarefaExistente.title = _taskController.text.trim();
                          tarefaExistente.time = horaFinal;
                          await _taskRepository.updateTask(tarefaExistente);
                        }
                        
                        // 2. NOVO: Limpa o texto e fecha o painel com segurança!
                        _taskController.clear();
                        fecharPainel.pop();
                      }
                    },
                      child: Text(
                        tarefaExistente == null ? 'Adicionar Tarefa' : 'Guardar Alterações', 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: azulEscuro,
        iconTheme: IconThemeData(color: areia),
        elevation: 0,
        title: Text('WorkOn', style: TextStyle(color: areia, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        actions: [
          // NOVO: Mostra uma nuvenzinha cortada no topo se estiver offline
          if (_isOffline)
            const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Icon(Icons.cloud_off, color: Colors.redAccent),
            ),
          IconButton(icon: Icon(Icons.notifications_none, color: areia), onPressed: () {}),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        backgroundColor: azulEscuro,
        child: ListView(
           padding: EdgeInsets.zero, // Remove a margem branca no topo
           children: [
             DrawerHeader(
                decoration: BoxDecoration(color: azulEscuro),
                // O StreamBuilder fica "escutando" o Firebase. Se o perfil mudar, ele atualiza aqui na hora!
                child: StreamBuilder<User?>(
                  stream: FirebaseAuth.instance.userChanges(),
                  builder: (context, snapshot) {
                    final user = snapshot.data;
                    
                    // Lógica inteligente: Se tiver nome, mostra. Se não, mostra 'WorkOn'
                    final nomeParaMostrar = (user?.displayName != null && user!.displayName!.isNotEmpty)
                        ? user.displayName!
                        : 'WorkOn';
                        
                    final fotoParaMostrar = user?.photoURL;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: areia,
                          // Se tiver foto na nuvem, mostra. Se não, mostra o ícone de pessoa.
                          backgroundImage: fotoParaMostrar != null ? NetworkImage(fotoParaMostrar) : null,
                          child: fotoParaMostrar == null
                              ? Icon(Icons.person, color: azulEscuro, size: 35)
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          nomeParaMostrar,
                          style: TextStyle(color: areia, fontSize: 20, fontWeight: FontWeight.bold),
                          maxLines: 1, // Impede que um nome gigante quebre o visual do menu
                          overflow: TextOverflow.ellipsis, // Coloca "..." se o nome for grande demais
                        ),
                      ],
                    );
                  }
                ),
              ),
             // 1. PORTA DO PERFIL (Agora vai para o ecrã com a foto!)
              ListTile(
                leading: Icon(Icons.settings, color: areia),
                title: Text('Configurações do Perfil', style: TextStyle(color: areia)),
                onTap: () {
                  Navigator.pop(context); // Fecha o menu
                  // FIO CORRIGIDO: Chama o ProfileScreen
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                },
              ),
              
              // 2. PORTA DE CLIENTES (Agora vai para a lista de clientes!)
              ListTile(
                leading: Icon(Icons.people, color: areia),
                title: Text('Gestão de Clientes', style: TextStyle(color: areia)),
                onTap: () {
                  Navigator.pop(context); // Fecha o menu
                  // FIO CORRIGIDO: Chama o ClientsScreen (e a armadilha foi removida)
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ClientsScreen()));
                },
              ),
             ListTile(
               leading: Icon(Icons.request_quote, color: areia),
               title: Text('Orçamentos (PDF)', style: TextStyle(color: areia)),
               onTap: () {
                 Navigator.pop(context);
                 Navigator.push(context, MaterialPageRoute(builder: (_) => const QuotesScreen()));
               },
             ),
             Divider(color: areia.withOpacity(0.3), height: 30),
             ListTile(
               leading: const Icon(Icons.logout, color: Colors.redAccent),
               title: const Text('Terminar Sessão', style: TextStyle(color: Colors.redAccent)),
               onTap: () async {
                 Navigator.pop(context);
                 await _authRepository.signOut();
               },
             )
           ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ------------------------------------------------------------------------
          // NOVO: BANNER DE AVISO OFFLINE (Aparece e desaparece suavemente)
          // ------------------------------------------------------------------------
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _isOffline ? 40 : 0,
            color: Colors.orangeAccent.withOpacity(0.9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wifi_off, color: azulEscuro, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Modo Offline. Tarefas guardadas localmente.',
                  style: TextStyle(color: azulEscuro, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
          ),

          Container(
            color: azulEscuro,
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 24, top: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _diaSelecionado.day == _hoje.day && _diaSelecionado.month == _hoje.month 
                      ? 'Hoje' : 'Data Selecionada',
                  style: TextStyle(color: areia.withOpacity(0.8), fontSize: 16),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_diasDaSemana[_diaSelecionado.weekday - 1]}, ${_diaSelecionado.day} ${_meses[_diaSelecionado.month - 1]}',
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: Icon(Icons.calendar_month, color: areia, size: 28),
                      onPressed: _abrirCalendarioCompleto,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _diasDoCalendario.length,
                    itemBuilder: (context, index) {
                      DateTime dataNoCarrossel = _diasDoCalendario[index];
                      bool isSelected = dataNoCarrossel.day == _diaSelecionado.day &&
                                        dataNoCarrossel.month == _diaSelecionado.month;

                      return GestureDetector(
                        onTap: () {
                          setState(() => _diaSelecionado = DateTime(dataNoCarrossel.year, dataNoCarrossel.month, dataNoCarrossel.day));
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 12),
                          width: 65,
                          decoration: BoxDecoration(
                            color: isSelected ? areia : azulEscuro.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isSelected ? Colors.transparent : areia.withOpacity(0.3)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                dataNoCarrossel.day.toString(),
                                style: TextStyle(color: isSelected ? azulEscuro : Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _diasDaSemana[dataNoCarrossel.weekday - 1],
                                style: TextStyle(color: isSelected ? azulEscuro : areia.withOpacity(0.8), fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // ------------------------------------------------------------------------
          // LISTA DE TAREFAS E BARRA DE PROGRESSO (Design Limpo)
          // ------------------------------------------------------------------------
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              // Colocamos o StreamBuilder a abraçar TUDO para a barra reagir em tempo real
              child: StreamBuilder<List<TaskModel>>(
                stream: _taskRepository.getTasksForDay(_diaSelecionado),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting && !_isOffline) {
                    return Center(child: CircularProgressIndicator(color: azulEscuro));
                  }
                  if (snapshot.hasError) {
                    return const Center(child: Text('Erro ao carregar tarefas.', style: TextStyle(color: Colors.red)));
                  }

                  final tarefasDoDia = snapshot.data ?? [];

                  // Ordenação Cronológica
                  tarefasDoDia.sort((a, b) {
                    if (a.time == null && b.time == null) return 0;
                    if (a.time == null) return 1;
                    if (b.time == null) return -1;
                    return a.time!.compareTo(b.time!);
                  });

                  // 1. MATEMÁTICA DO PROGRESSO
                  final int totalTarefas = tarefasDoDia.length;
                  final int tarefasConcluidas = tarefasDoDia.where((t) => t.isDone).length;
                  final double progresso = totalTarefas == 0 ? 0.0 : tarefasConcluidas / totalTarefas;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. TÍTULO E CONTADOR DISCRETO
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Tarefas do Dia', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: azulEscuro)),
                          if (totalTarefas > 0)
                            Text(
                              '$tarefasConcluidas de $totalTarefas',
                              style: TextStyle(color: azulEscuro.withOpacity(0.6), fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                        ],
                      ),
                      
                      // 3. BARRA DE PROGRESSO FININHA (Só aparece se houver tarefas)
                      if (totalTarefas > 0) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: AnimatedProgressBar(
                            progresso: progresso, 
                            corBase: azulEscuro.withOpacity(0.1), 
                            corPreenchimento: progresso == 1.0 ? Colors.green : azulEscuro,
                          ),
                        ),
                      ],
                      
                      const SizedBox(height: 16),
                      
                      // 4. A LISTA DE TAREFAS
                      // 4. A LISTA DE TAREFAS
                      Expanded(
                        child: tarefasDoDia.isEmpty
                            ? const Center(
                                child: Text('Sem tarefas para este dia 🎉', style: TextStyle(color: Colors.grey, fontSize: 16)),
                              )
                            : ListView.builder(
                                // ------------------------------------------------------------------
                                // NOVO: Espaço extra no fundo para a última tarefa fugir do botão '+'
                                // ------------------------------------------------------------------
                                padding: const EdgeInsets.only(bottom: 80), 
                                itemCount: tarefasDoDia.length,
                                itemBuilder: (context, index) {
                                  return _buildTaskCard(tarefasDoDia[index]);
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ), // Fim da Column do body
      floatingActionButton: FloatingActionButton(
        backgroundColor: areia,
        foregroundColor: azulEscuro,
        onPressed: () => _abrirPainelTarefa(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTaskCard(TaskModel task) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 30),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text('Excluir Tarefa', style: TextStyle(color: azulEscuro, fontWeight: FontWeight.bold)),
              content: const Text('Tem a certeza que deseja excluir esta tarefa? Esta ação não pode ser desfeita.'),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text('Cancelar', style: TextStyle(color: azulEscuro))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Excluir'),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (direction) async {
        await _taskRepository.deleteTask(task.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tarefa excluída com sucesso.'), backgroundColor: Colors.redAccent),
          );
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: azulEscuro.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.assignment_outlined, color: azulEscuro),
          ),
          title: Text(
            task.title,
            style: TextStyle(fontWeight: FontWeight.bold, color: azulEscuro, decoration: task.isDone ? TextDecoration.lineThrough : null),
          ),
          subtitle: task.time != null
              ? Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${task.time!.hour.toString().padLeft(2, '0')}:${task.time!.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                )
              : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.grey),
                onPressed: () => _abrirPainelTarefa(tarefaExistente: task),
              ),
              Checkbox(
                value: task.isDone,
                activeColor: azulEscuro,
                onChanged: (bool? value) async {
                  task.isDone = value ?? false;
                  await _taskRepository.updateTask(task);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
  
}
  class AnimatedProgressBar extends StatelessWidget {
  final double progresso;
  final Color corBase;
  final Color corPreenchimento;

  const AnimatedProgressBar({
    super.key,
    required this.progresso,
    required this.corBase,
    required this.corPreenchimento,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      tween: Tween<double>(begin: 0, end: progresso),
      builder: (context, value, _) {
        return LinearProgressIndicator(
          value: value,
          minHeight: 6, // Super fina e elegante
          backgroundColor: corBase,
          valueColor: AlwaysStoppedAnimation<Color>(corPreenchimento),
        );
      },
    );
  }
  
}
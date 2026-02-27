import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/aluno.dart';
import 'form_aluno.dart';

class ListaAlunos extends StatefulWidget {
  const ListaAlunos({super.key});

  @override
  State<ListaAlunos> createState() => _ListaAlunosState();
}

class _ListaAlunosState extends State<ListaAlunos> {
  List<Aluno> _alunos = [];

  @override
  void initState() {
    super.initState();
    _carregarAlunos();
  }

  Future<void> _carregarAlunos() async {
    final lista = await DBHelper.instancia.buscarAlunos();
    setState(() => _alunos = lista);
  }

  Future<void> _excluirAluno(int id) async {
    await DBHelper.instancia.excluirAluno(id);
    _carregarAlunos();
  }

  void _confirmarExclusao(Aluno aluno) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir Aluno'),
        content: Text('Deseja excluir "${aluno.nomeCompleto}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _excluirAluno(aluno.id!);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  void _abrirFormulario({Aluno? aluno}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormAluno(aluno: aluno)),
    );
    _carregarAlunos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alunos Cadastrados'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: _alunos.isEmpty
          ? const Center(
              child: Text(
                'Nenhum aluno cadastrado.\nToque no + para adicionar.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: _alunos.length,
              itemBuilder: (context, index) {
                final aluno = _alunos[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo,
                      child: Text(
                        aluno.nomeCompleto[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      aluno.nomeCompleto,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Matrícula: ${aluno.matricula}\n${aluno.email}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.indigo),
                          onPressed: () => _abrirFormulario(aluno: aluno),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmarExclusao(aluno),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        onPressed: () => _abrirFormulario(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
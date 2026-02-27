import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/aluno.dart';

class FormAluno extends StatefulWidget {
  final Aluno? aluno; // se vier preenchido=edição, se vier nulo = inserção

  const FormAluno({super.key, this.aluno});

  @override
  State<FormAluno> createState() => _FormAlunoState();
}
class _FormAlunoState extends State<FormAluno> {
  final _formKey = GlobalKey<FormState>(); // Chave para validar o formulário
  late TextEditingController _nomeCtrl;
  late TextEditingController _matriculaCtrl;
  late TextEditingController _telefoneCtrl;
  late TextEditingController _emailCtrl;

  bool get _editando => widget.aluno != null;

  @override
  void initState() {
    super.initState();
    // Se estiver editando, preenche os campos com os dados atuais
    _nomeCtrl = TextEditingController(text: widget.aluno?.nomeCompleto ?? '');
    _matriculaCtrl = TextEditingController(text: widget.aluno?.matricula ?? '');
    _telefoneCtrl = TextEditingController(text: widget.aluno?.telefone ?? '');
    _emailCtrl = TextEditingController(text: widget.aluno?.email ?? '');
  }
@override
  void dispose() {
    // Libera memória dos controllers quando a tela fecha
    _nomeCtrl.dispose();
    _matriculaCtrl.dispose();
    _telefoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return; // Para se tiver erro

    final aluno = Aluno(
      id: widget.aluno?.id,
      nomeCompleto: _nomeCtrl.text.trim(),
      matricula: _matriculaCtrl.text.trim(),
      telefone: _telefoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
    );

    if (_editando) {
      await DBHelper.instancia.atualizarAluno(aluno);
    } else {
      await DBHelper.instancia.inserirAluno(aluno);
    }

    if (mounted) Navigator.pop(context); // Volta para a lista
  }

  Widget _campo({
    required String label,
    required TextEditingController controller,
    required IconData icone,
    TextInputType tipo = TextInputType.text,
    String? Function(String?)? validador,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: tipo,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icone, color: Colors.indigo),
          border: const OutlineInputBorder(),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.indigo, width: 2),
          ),
        ),
        validator: validador ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Campo obrigatório';
              }
              return null;
            },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar Aluno' : 'Novo Aluno'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _campo(
                label: 'Nome Completo',
                controller: _nomeCtrl,
                icone: Icons.person,
              ),
              _campo(
                label: 'Matrícula',
                controller: _matriculaCtrl,
                icone: Icons.badge,
                tipo: TextInputType.number,
              ),
              _campo(
                label: 'Telefone',
                controller: _telefoneCtrl,
                icone: Icons.phone,
                tipo: TextInputType.phone,
              ),
              _campo(
                label: 'E-mail',
                controller: _emailCtrl,
                icone: Icons.email,
                tipo: TextInputType.emailAddress,
                validador: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Campo obrigatório';
                  }
                  if (!value.contains('@') || !value.contains('.')) {
                    return 'E-mail inválido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _salvar,
                  icon: Icon(_editando ? Icons.save : Icons.add),
                  label: Text(
                    _editando ? 'Salvar Alterações' : 'Cadastrar Aluno',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

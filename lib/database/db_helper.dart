import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/aluno.dart';

class DBHelper {
  //padrão  singleton: garante que so existe uma instancia do banco
  static final DBHelper instancia = DBHelper._interno();
  static Database? _banco;

  DBHelper._interno();
  //abre ou cria o banco de dados
  Future<Database> get banco async {
    if (_banco != null) return _banco!;
    _banco = await _iniciarBanco();
    return _banco!;
  }
  Future<Database> _iniciarBanco() async {
    final caminho = join(await getDatabasesPath(), 'alunos.db');
    return await openDatabase(
      caminho,
    version: 1,
    onCreate: (db, version) async {
      // cria a tabela quando o banco é criado pela primeira vez
      await db.execute('''
        CREATE TABLE alunos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nomeCompleto TEXT NOT NULL,
        matricula TEXT NOT NULL,
        telefone TEXT NOT NULL,
        email TEXT NOT NULL
      )
    ''');
    },
  );
}

//CREATE = inserir novo aluno
Future<int> inserirAluno(Aluno aluno) async {
  final db = await banco; // await (so pode ser usado com async), espera uma promisse=promessa terminar
  return await db.insert('alunos', aluno.toMap());
}
//READ = buscar todos os alunos
Future<List<Aluno>> buscarAlunos() async {
  final db = await banco;
  final resultado = await db.query('alunos',orderBy: 'nomeCompleto ASC');
  return resultado.map((map) => Aluno.fromMap(map)).toList();
}
//UPDATE= Atualizar aluno existente
Future<int> atualizarAluno(Aluno aluno) async {
  final db =await banco;
  return await db.update(
  'alunos',
  aluno.toMap(),
  where: 'id = ?',
  whereArgs: [aluno.id],
  );
}
//DELETE= excluir aluno
Future<int> excluirAluno(int id) async {
  final db =await banco;
  return await db.delete(
    'alunos',
    where: 'id = ?',
    whereArgs: [id],
  );
  }
}
class Aluno {
  int? id;
  String nomeCompleto;
  String matricula;
  String telefone;
  String email;
  
  Aluno({
    this.id,
    required this.nomeCompleto,
    required this.matricula,
    required this.telefone,
    required this.email,
  
});

//conversão pro sql entender
Map<String, dynamic> toMap() {
  return {
    'id' : id,
    'nomeCompleto' : nomeCompleto,
    'matricula' : matricula,
    'telefone' : telefone,
    'email' : email,
  };
}
//cria um aluno a partir de um map( "lingua" q o sql entende)
factory Aluno.fromMap(Map<String, dynamic> map) {
  return Aluno(
    id: map['id'],
    nomeCompleto: map['nomeCompleto'],
    matricula: map['matricula'],
    telefone: map['telefone'],
    email: map['email'],

  );
}
}
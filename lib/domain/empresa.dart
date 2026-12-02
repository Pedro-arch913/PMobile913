class Empresa {
  
  static const double latitudePadrao = -9.74556307057823;
  static const double longitudePadrao = -36.631331541524695;

  late int id;
  late String nome;
  late String informacao;
  late String horario;
  late double avaliacao;
  late String avatar;
  double latitude = latitudePadrao;
  double longitude = longitudePadrao;

  Empresa({
    required this.id,
    required this.nome,
    required this.informacao,
    required this.horario,
    required this.avaliacao,
    required this.avatar,
  });

  Empresa.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nome = json['nome'];
    informacao = json['informacao'];
    horario = json['horario'];
    avaliacao = json['avaliacao'].toDouble();
    avatar = '';
    if (json['latitude'] != null && json['longitude'] != null) {
      latitude = json['latitude'].toDouble();
      longitude = json['longitude'].toDouble();
    }
  }
}
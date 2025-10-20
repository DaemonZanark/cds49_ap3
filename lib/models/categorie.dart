// dataclasse permettant de représenter une question

class Categorie {
  final int id;
  final String libelle;
  final int questionCount;

  Categorie({required this.id, required this.libelle, required this.questionCount});

  // factory pour créer une instance de Question à partir d'un JSON
  factory Categorie.fromJson(Map<String, dynamic> json) {
    return Categorie(
      id: json['idCategorie'],
      libelle: json['libelleCategorie'],
      questionCount: json['question_count'].toInt(),
    );
  }
}
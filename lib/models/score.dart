class Score {
  int? id;
  final int? apiResultatId;
  final int score;
  final int nbQuestions;
  final DateTime date; // Sera toujours UTC en interne
  final int? categorieId;
  String? libelleCategorie;
  final int userId;

  Score({
    this.id,
    this.apiResultatId,
    required this.score,
    required this.nbQuestions,
    required this.date,
    this.categorieId,
    this.libelleCategorie,
    required this.userId,
  });

  // Convertit un objet Score en Map pour l'insertion en DB locale (stockage UTC).
  Map<String, dynamic> toMap() {
    return {
      'apiResultatId': apiResultatId,
      'score': score,
      'nbQuestions': nbQuestions,
      'date': date.toUtc().toIso8601String(), // Stocke en UTC
      'categorieId': categorieId,
      'userId': userId,
    };
  }

  // Crée un objet Score depuis l'API (parse et convertit en UTC).
  factory Score.fromApiMap(Map<String, dynamic> map, {required int userId}) {
    return Score(
      id: null,
      apiResultatId: map['idresultat'] as int?,
      score: map['score'],
      nbQuestions: map['nbquestions'],
      // Supposons que l'API renvoie une date locale, nous la convertissons en UTC
      date: DateTime.parse(map['dateresultat']).toUtc(), 
      categorieId: map['categorieId'] as int?,
      userId: userId,
    );
  }

  // Crée un objet Score depuis la base de données locale (parse et convertit en UTC).
  factory Score.fromDbMap(Map<String, dynamic> map) {
    return Score(
      id: map['id'],
      apiResultatId: map['apiResultatId'] as int?,
      score: map['score'],
      nbQuestions: map['nbQuestions'],
      // Supposons que la DB locale stocke en UTC, nous la parse et vérifions qu'elle est en UTC
      // Si elle était stockée localement avant, toUtc() assurera la cohérence
      date: DateTime.parse(map['date'] as String).toUtc(), 
      categorieId: map['categorieId'] as int?,
      userId: map['userId'] as int,
    );
  }
}

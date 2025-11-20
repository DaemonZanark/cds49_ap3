class User {

  final int ideleve;
  final String? nomeleve; // CORRIGÉ : Rendu nullable
  final String? prenomeleve; // CORRIGÉ : Rendu nullable
  final String? emaileleve; // CORRIGÉ : Rendu nullable
  final String? datenaissanceeleve;


  User({
    required this.ideleve,
    this.nomeleve, // Rendu optionnel
    this.prenomeleve, // Rendu optionnel
    this.emaileleve, // Rendu optionnel
    this.datenaissanceeleve
  });

  factory User.fromJson(Map<String, dynamic> json) {

    return User(
      ideleve: json['ideleve'] as int, // Assurez-vous que ideleve est un int
      nomeleve: json['nomeleve'] as String?, // Récupéré comme String?
      prenomeleve: json['prenomeleve'] as String?, // Récupéré comme String?
      emaileleve: json['emaileleve'] as String?, // Récupéré comme String?
      datenaissanceeleve: json['datenaissanceeleve'] as String? // Récupéré comme String?
    );
  }

}
class User {

  final int ideleve;
  final String nomeleve;
  final String prenomeleve;
  final String emaileleve;
  final String? datenaissanceeleve;


  User({
    required this.ideleve,
    required this.nomeleve,
    required this.prenomeleve,
    required this.emaileleve,
    this.datenaissanceeleve
  });

  factory User.fromJson(Map<String, dynamic> json) {

    return User(
      ideleve: json['ideleve'],
      nomeleve: json['nomeleve'],
      prenomeleve: json['prenomeleve'],
      emaileleve: json['emaileleve'],
      datenaissanceeleve: json['datenaissanceeleve']
    );
  }

}
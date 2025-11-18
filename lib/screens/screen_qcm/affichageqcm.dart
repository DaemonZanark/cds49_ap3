import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mobil_cds49/models/questionavecreponse.dart';
import 'package:mobil_cds49/models/reponse.dart';
import 'package:mobil_cds49/screens/screen_qcm/gestionscore.dart';
import 'package:mobil_cds49/screens/screen_qcm/modelaffichagequestion.dart';
import 'package:mobil_cds49/services/api/gestion_question/question_api.dart';

//Gestion de l'affichage du QCM

class AffichageQCM extends StatefulWidget {
  final void Function(Widget)? onNavigate;
  final int nbQuestions;
  final int? categorieId;

  const AffichageQCM(
      {
        super.key,
        required this.nbQuestions,
        required this.categorieId,
        required this.onNavigate
      });

  @override
  State<AffichageQCM> createState() => _AffichageQCM();
}

class _AffichageQCM extends State<AffichageQCM> {
  late Future<List<QuestionAvecReponses>> _futureQuestions;
  List<QuestionAvecReponses> _questions = [];
  int _currentIndex = 0;
  int score = 0;

  Timer? _timer;
  int _tempsRestant = 20;

  @override
  void initState() {
    super.initState();    
    _futureQuestions = QuestionApi().getQuestion(widget.nbQuestions, widget.categorieId);
    // Démarre le timer une fois que les questions sont chargées
    _futureQuestions.then((_) {
      if (mounted) { // Vérifie si le widget est toujours dans l'arbre
        _startTimer();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Annule le timer pour éviter les fuites de mémoire
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel(); // Annule le timer précédent s'il existe
    setState(() {
      _tempsRestant = 20; // Réinitialise le temps
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_tempsRestant > 0) {
        setState(() {
          _tempsRestant--;
        });
      } else {
        _timer?.cancel();
        // Le temps est écoulé, passe à la question suivante avec 0 point
        _chargerProchaineQuestion([]); 
      }
    });
  }

  // Charge la prochaine question et vérifie les réponses sélectionnées
  void _chargerProchaineQuestion(List<Reponse> reponsesCochees) {
    _timer?.cancel(); // Arrête le timer dès que l'utilisateur répond

    // Si la liste des réponses est vide, le score n'est pas incrémenté.
    if (reponsesCochees.isNotEmpty) {
      final bonnesReponses = _questions[_currentIndex]
        .reponses
        .where((r) => r.valide == 1)
        .toSet();

      final selectionsUtilisateur = reponsesCochees.toSet();
      // Vérifie si toutes les réponses sélectionnées par l'utilisateur sont correctes
      bool toutesBonnes =
          selectionsUtilisateur.length == bonnesReponses.length &&
          selectionsUtilisateur.containsAll(bonnesReponses);

      //SI toutes les réponses sélectionnées sont correctes, on incrémente le score
      if (toutesBonnes) {
        score++;
      }
    }
      
   // Passe à la question suivante ou affiche le score final si c'est la dernière question 
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _startTimer(); // Démarre le timer pour la nouvelle question
    } else {
      widget.onNavigate?.call(
                    GestionScore(
                      key: UniqueKey(),
                      nbQuestionsTotal: widget.nbQuestions,
                      scoreRealise: score,
                      categorieId: widget.categorieId,
                    ),
                  );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<QuestionAvecReponses>>(
        future: _futureQuestions,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Erreur : ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucune question disponible"));
          }
     
          _questions = snapshot.data!;
     
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.timer, color: _tempsRestant <= 5 ? Colors.red : Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      'Temps restant : $_tempsRestant',
                      style: TextStyle(
                        fontSize: 20, 
                        fontWeight: FontWeight.bold, 
                        color: _tempsRestant <= 5 ? Colors.red : Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: QuestionWidget(
                  questionData: _questions[_currentIndex],            
                  onNext: () => _chargerProchaineQuestion([]),
                  onNextWithReponses: _chargerProchaineQuestion,
                ),
              ),
            ],
          );
        },
      );
  }
}
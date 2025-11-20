import 'package:flutter/material.dart';
import 'package:mobil_cds49/main.dart';
import 'package:mobil_cds49/models/score.dart';
import 'package:mobil_cds49/services/api/gestion_score/score_api.dart';
import 'package:mobil_cds49/services/database_service.dart';
import 'package:mobil_cds49/services/gestion_token/token.dart';

class GestionScore extends StatefulWidget {
  final int nbQuestionsTotal;
  final int scoreRealise;
  final int? categorieId;

  const GestionScore({super.key, required this.nbQuestionsTotal, required this.scoreRealise, this.categorieId});

  @override
  State<GestionScore> createState() => _GestionScoreState();
}

class _GestionScoreState extends State<GestionScore> {
  bool _isSending = false; // NOUVEAU : État pour savoir si l'envoi est en cours

  void _envoyerScoreEtNaviguer() async {
    if (_isSending) return; // Empêche les appuis multiples si déjà en cours

    setState(() {
      _isSending = true; // Indique que l'envoi a commencé
    });

    final userId = await GestionToken.getUserIdFromToken();
    if (userId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur: Utilisateur non connecté pour enregistrer le score.")),
        );
      }
      setState(() {
        _isSending = false; // Réinitialise l'état en cas d'erreur préliminaire
      });
      return;
    }

    final newLocalScore = Score(
      apiResultatId: null, 
      score: widget.scoreRealise,
      nbQuestions: widget.nbQuestionsTotal,
      date: DateTime.now().toUtc(),
      categorieId: widget.categorieId,
      userId: userId,
    );

    try {
      final apiCall = ScoreApi.envoyerScore(
        newLocalScore.score,
        newLocalScore.nbQuestions,
        newLocalScore.categorieId,
      );
      
      final dbCall = DatabaseService.instance.insert(newLocalScore);

      final statusCode = await apiCall;
      
      dbCall.catchError((error) {
        print("Erreur de sauvegarde locale: $error");
        // Ne pas retourner error ici, car apiCall est le principal wait
      });

      if (!mounted) return;

      if (statusCode == 200) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const MyHomePage(title: 'CDS 49')),
          (Route<dynamic> route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur lors de l'envoi du score")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Une erreur inattendue est survenue: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false; // Réinitialise l'état d'envoi une fois terminé (succès ou échec)
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Votre score est de : ${widget.scoreRealise} / ${widget.nbQuestionsTotal}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            // Désactive le bouton si l'envoi est en cours
            onPressed: _isSending ? null : _envoyerScoreEtNaviguer,
            child: _isSending // Affiche un indicateur de chargement si l'envoi est en cours
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Retour à l\'accueil'),
          ),
        ],
      ),
    );
  }
}

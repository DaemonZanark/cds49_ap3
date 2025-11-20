import 'package:flutter/material.dart';
import 'package:mobil_cds49/models/questionavecreponse.dart';
import 'package:mobil_cds49/models/reponse.dart';
import 'package:mobil_cds49/services/api/config.dart';
import 'package:cached_network_image/cached_network_image.dart'; // NOUVEAU : Import pour la mise en cache des images

// Affiche une question avec ses réponses

class QuestionWidget extends StatefulWidget {
  final QuestionAvecReponses questionData;
  final VoidCallback onNext;  
  final Function(List<Reponse>) onNextWithReponses;

  const QuestionWidget({
    super.key,
    required this.questionData,
    required this.onNext,
    required this.onNextWithReponses,
  });
  
  @override
  State<QuestionWidget> createState() => _QuestionWidgetState();
}

class _QuestionWidgetState extends State<QuestionWidget> {
  late List<bool> _selections;
  
  @override
  void initState() {
    super.initState();
    _selections = List.generate(widget.questionData.reponses.length, (_) => false);
  }
  

  // Récupère les réponses cochées
  List<Reponse> getReponsesSelect() {
    final reponses = widget.questionData.reponses;
    return List.generate(reponses.length, (index) {
      if (_selections[index]) return reponses[index];
      return null;
    }).whereType<Reponse>().toList();
  }

  @override
  // Met à jour les cases à cocher si la question change (RAZ des sélections)
  void didUpdateWidget(covariant QuestionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.questionData != widget.questionData) {
        _selections = List.generate(widget.questionData.reponses.length, (_) => false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final question = widget.questionData.question;
    final reponses = widget.questionData.reponses;
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Text(
            question.libelle,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          // NOUVEAU : Utilisation de CachedNetworkImage pour la mise en cache et le placeholder
          CachedNetworkImage(
            imageUrl: '${AppConfig.apiBaseUrl}/public/images/${question.image}',
            height: 150,
            fit: BoxFit.contain, // Ajuste l'image pour qu'elle tienne dans l'espace alloué
            placeholder: (context, url) => const Center(child: CircularProgressIndicator()), // Affiche un indicateur de chargement
            errorWidget: (context, url, error) => const Text("Image non disponible"), // Gère les erreurs de chargement
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: reponses.length,
              itemBuilder: (context, index) {
                return CheckboxListTile(
                  title: Text(reponses[index].libelle),
                  value: _selections[index],
                  onChanged: (bool? selected) {
                    setState(() {
                      _selections[index] = selected ?? false;
                    });
                  },
                );
              },
            ),
          ),
          ElevatedButton(
            onPressed: () {
                  final reponsesCochees = getReponsesSelect();
                  widget.onNextWithReponses(reponsesCochees);
                },
            child: const Text("Question suivante"),
          ),
        ],
      ),
    );
  }
}

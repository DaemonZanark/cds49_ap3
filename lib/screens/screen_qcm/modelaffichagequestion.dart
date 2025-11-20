import 'package:flutter/material.dart';
import 'package:mobil_cds49/models/questionavecreponse.dart';
import 'package:mobil_cds49/models/reponse.dart';
import 'package:mobil_cds49/services/api/config.dart';
import 'package:cached_network_image/cached_network_image.dart';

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
  
  List<Reponse> getReponsesSelect() {
    final reponses = widget.questionData.reponses;
    return List.generate(reponses.length, (index) {
      if (_selections[index]) return reponses[index];
      return null;
    }).whereType<Reponse>().toList();
  }

  @override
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
    
    // NOUVEAU : Récupération des dimensions de l'écran POUR L'IMAGE UNIQUEMENT
    final screenSize = MediaQuery.of(context).size;
    final double imageHeight = screenSize.height * 0.3; // 30% de la hauteur de l'écran

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Text(
            question.libelle,
            textAlign: TextAlign.center,
            // CORRIGÉ : Retour à une taille de police fixe
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          // Image avec une taille adaptative
          CachedNetworkImage(
            imageUrl: '${AppConfig.apiBaseUrl}/public/images/${question.image}',
            height: imageHeight, // Utilise la hauteur dynamique
            fit: BoxFit.contain,
            placeholder: (context, url) => Container(
              height: imageHeight,
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              height: imageHeight,
              child: const Center(child: Text("Image non disponible")),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: reponses.length,
              itemBuilder: (context, index) {
                final isSelected = _selections[index];
                return Card(
                  elevation: isSelected ? 6 : 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 6.0),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                    leading: Icon(
                      isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                      color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
                    ),
                    // CORRIGÉ : Retour à une taille de police fixe pour les réponses
                    title: Text(reponses[index].libelle, style: const TextStyle(fontSize: 16)),
                    onTap: () {
                      setState(() {
                        _selections[index] = !_selections[index];
                      });
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              textStyle: const TextStyle(fontSize: 18),
            ),
            onPressed: () {
                  final reponsesCochees = getReponsesSelect();
                  widget.onNextWithReponses(reponsesCochees);
                },
            child: const Text("Valider"),
          ),
        ],
      ),
    );
  }
}

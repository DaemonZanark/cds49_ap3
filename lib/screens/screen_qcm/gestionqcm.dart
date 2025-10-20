import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mobil_cds49/models/question.dart';
import 'package:mobil_cds49/screens/screen_qcm/affichageqcm.dart';
import 'package:mobil_cds49/services/api/gestion_categorie/categorie_api.dart';
import 'package:mobil_cds49/services/api/gestion_question/question_api.dart';

import '../../models/categorie.dart';


// Ecran permettant de sélectionner le nombre de questions et la catégorie pour un QCM
class CodeQCM extends StatefulWidget {
  final void Function(Widget)? onNavigate;
  const CodeQCM({super.key, this.onNavigate});

  @override
  State<CodeQCM> createState() => _CodeQCMState();
}

class _CodeQCMState extends State<CodeQCM> {
  // Nombre de questions par défault 
  int selectedNumber = 40;
  bool randomQuestion = true;
  final CategorieApi categorieApi = CategorieApi();
  late Future<List<Categorie>> futureCategories;
  int? selectedCategorieId;

  List<Categorie> _allCategories = [];
  final List<int> _originalQuestionCounts = const [10, 20, 40];
  List<int> _availableQuestionCounts = const [10, 20, 40];


  // Sélectionne la catégorie de questions


  // Initialise la liste des dropdown items à partir des valeurs définies
  @override
  void initState() {
    super.initState();

    futureCategories = categorieApi.getCategorie();
  }

  void _updateAvailableQuestionCounts(int? categoryId) {
    // On trouve la catégorie sélectionnée dans notre liste
    if (categoryId == null) {
      setState(() {
        _availableQuestionCounts = List.from(_originalQuestionCounts);
      });
      return;
    }

    final selectedCategory = _allCategories.firstWhere(
          (cat) => cat.id == categoryId,
      orElse: () => _allCategories.first, // Fallback de sécurité
    );

    // On filtre les options de nombre de questions
    setState(() {
      _availableQuestionCounts = _originalQuestionCounts
          .where((count) => count <= selectedCategory.questionCount)
          .toList();

      // Si la liste filtrée est vide (ex: la catégorie a moins de 10 questions)
      // on peut ajouter le nombre max de questions de la catégorie.
      if (_availableQuestionCounts.isEmpty &&
          selectedCategory.questionCount > 0) {
        _availableQuestionCounts.add(selectedCategory.questionCount);
      }

      // Important : si le nombre de questions actuellement sélectionné n'est plus valide,
      // on sélectionne la plus haute valeur possible.
      if (!_availableQuestionCounts.contains(selectedNumber)) {
        selectedNumber = _availableQuestionCounts.isNotEmpty
            ? _availableQuestionCounts.last
            : selectedCategory.questionCount; // Fallback
      }
    });
  }

  void categorieRandom() {
    setState(() {
      randomQuestion = !randomQuestion;
      // Si on active le mode aléatoire, on réinitialise les options de nombre de questions
      if (randomQuestion) {
        _availableQuestionCounts = List.from(_originalQuestionCounts);
        if (!_availableQuestionCounts.contains(selectedNumber)) {
          selectedNumber = 40; // valeur par défaut
        }
      } else {
        // Si on désactive le mode aléatoire, on met à jour les options avec la catégorie actuellement sélectionnée
        _updateAvailableQuestionCounts(selectedCategorieId);
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Chevrollier Driving School',
              style: TextStyle(
                fontSize: 22,
              ),
            ),
            SizedBox(height: 24),

            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                        'Nombre de questions', style: TextStyle(fontSize: 18)),
                    DropdownButton<int>(
                      value: selectedNumber,
                      items: _availableQuestionCounts.map((value) {
                        return DropdownMenuItem<int>(
                          value: value,
                          child: Text('$value'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedNumber = value!;
                        });
                      },
                      isExpanded: true,
                    ),
                  ],
                ),
              ),
            ),


            // Dans la méthode build() de _CodeQCMState
            Card(
              margin: const EdgeInsets.all(16),
              child: Opacity(
                opacity: randomQuestion ? 0.5 : 1.0,
                // Grisé si le mode aléatoire est actif
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Catégorie de questions',
                          style: TextStyle(fontSize: 18)),
                      FutureBuilder<List<Categorie>>(
                        future: futureCategories,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState
                              .waiting) {
                            return Center(child: CircularProgressIndicator());
                          }
                          if (snapshot.hasError) {
                            return Center(
                                child: Text("Erreur: ${snapshot.error}"));
                          }
                          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                            _allCategories = snapshot.data!;
                            if (selectedCategorieId == null) {
                              selectedCategorieId = _allCategories.first.id;
                              // On met à jour les nombres de questions la première fois
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (!randomQuestion) {
                                  _updateAvailableQuestionCounts(
                                      _allCategories.first.id);
                                }
                              });
                            }

                            return DropdownButton<int>(
                              value: selectedCategorieId,
                              items: _allCategories.map((Categorie categorie) {
                                return DropdownMenuItem<int>(
                                  value: categorie.id,
                                  child: Text(categorie.libelle),
                                );
                              }).toList(),
                              // Si 'randomQuestion' est true, onChanged est null, ce qui désactive le dropdown
                              onChanged: randomQuestion ? null : (
                                  int? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    selectedCategorieId = newValue;
                                  });
                                  // On met à jour les options de nombre de questions
                                  _updateAvailableQuestionCounts(newValue);
                                }
                              },
                              isExpanded: true,
                            );
                          }
                          return const Center(
                              child: Text('Aucune catégorie trouvée.'));
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),


            // Gestion de la catégorie de questions
            SizedBox(height: 64),
            InkWell(
              onTap: categorieRandom,
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: randomQuestion ? Border.all(color: Theme
                      .of(context)
                      .primaryColor, width: 2) : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: randomQuestion ? 8 : 2,
                      offset: Offset(0, randomQuestion ? 4 : 1),
                    ),
                  ],
                  color: Theme
                      .of(context)
                      .cardColor,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 32, horizontal: 40),
                  child: Column(
                    children: [
                      Icon(FontAwesomeIcons.shuffle, size: 40),
                      Text('Questions aléatoire', style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),

            //Espace entre les éléments
            SizedBox(height: 24),
            // Bouton pour valider la sélection et naviguer vers l'écran de QCM
            ElevatedButton(
              onPressed: () {
                if (!randomQuestion && selectedCategorieId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text(
                          'Veuillez sélectionner une catégorie.'))
                  );
                  return; // On arrête l'exécution
                }
                widget.onNavigate?.call(
                  AffichageQCM(
                    key: UniqueKey(),
                    nbQuestions: selectedNumber,
                    categorieId: randomQuestion ? null : selectedCategorieId!,
                    onNavigate: widget.onNavigate,
                  ),
                );
              },
              child: const Text('Valider'),
            ),
          ],
        ),
      ),
    );
  }
}
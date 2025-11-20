import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mobil_cds49/screens/screen_qcm/affichageqcm.dart';
import 'package:mobil_cds49/services/api/gestion_categorie/categorie_api.dart';
import '../../models/categorie.dart';

class CodeQCM extends StatefulWidget {
  final void Function(Widget)? onNavigate;
  const CodeQCM({super.key, this.onNavigate});

  @override
  State<CodeQCM> createState() => _CodeQCMState();
}

class _CodeQCMState extends State<CodeQCM> {
  int selectedNumber = 40;
  bool randomQuestion = true;
  final CategorieApi categorieApi = CategorieApi();
  late Future<List<Categorie>> futureCategories;
  int? selectedCategorieId;
  bool _isPressed = false; // NOUVEAU : État pour l'animation du bouton

  List<Categorie> _allCategories = [];
  final List<int> _originalQuestionCounts = const [10, 20, 40];
  List<int> _availableQuestionCounts = const [10, 20, 40];

  @override
  void initState() {
    super.initState();
    futureCategories = categorieApi.getCategorie();
  }

  void _updateAvailableQuestionCounts(int? categoryId) {
    if (categoryId == null) {
      setState(() => _availableQuestionCounts = List.from(_originalQuestionCounts));
      return;
    }

    final selectedCategory = _allCategories.firstWhere((cat) => cat.id == categoryId, orElse: () => _allCategories.first);

    setState(() {
      _availableQuestionCounts = _originalQuestionCounts.where((count) => count <= selectedCategory.questionCount).toList();
      if (_availableQuestionCounts.isEmpty && selectedCategory.questionCount > 0) {
        _availableQuestionCounts.add(selectedCategory.questionCount);
      }
      if (!_availableQuestionCounts.contains(selectedNumber)) {
        selectedNumber = _availableQuestionCounts.isNotEmpty ? _availableQuestionCounts.last : selectedCategory.questionCount;
      }
    });
  }

  void categorieRandom() {
    setState(() {
      randomQuestion = !randomQuestion;
      if (randomQuestion) {
        _availableQuestionCounts = List.from(_originalQuestionCounts);
        if (!_availableQuestionCounts.contains(selectedNumber)) {
          selectedNumber = 40;
        }
      } else {
        _updateAvailableQuestionCounts(selectedCategorieId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Préparer votre QCM',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
              ),
              const SizedBox(height: 24),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Nombre de questions', style: TextStyle(fontSize: 18)),
                      DropdownButton<int>(
                        value: selectedNumber,
                        items: _availableQuestionCounts.map((value) => DropdownMenuItem<int>(value: value, child: Text('$value'))).toList(),
                        onChanged: (value) => setState(() => selectedNumber = value!),
                        isExpanded: true,
                        underline: Container(height: 2, color: Theme.of(context).primaryColor),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 4,
                child: Opacity(
                  opacity: randomQuestion ? 0.5 : 1.0,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text('Catégorie de questions', style: TextStyle(fontSize: 18)),
                        FutureBuilder<List<Categorie>>(
                          future: futureCategories,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator());
                            }
                            if (snapshot.hasError) {
                              return Center(child: Text("Erreur: ${snapshot.error}"));
                            }
                            if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                              _allCategories = snapshot.data!;
                              if (selectedCategorieId == null) {
                                selectedCategorieId = _allCategories.first.id;
                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                  if (!randomQuestion) {
                                    _updateAvailableQuestionCounts(_allCategories.first.id);
                                  }
                                });
                              }
                              return DropdownButton<int>(
                                value: selectedCategorieId,
                                items: _allCategories.map((Categorie cat) => DropdownMenuItem<int>(value: cat.id, child: Text(cat.libelle))).toList(),
                                onChanged: randomQuestion ? null : (int? newValue) {
                                  if (newValue != null) {
                                    setState(() => selectedCategorieId = newValue);
                                    _updateAvailableQuestionCounts(newValue);
                                  }
                                },
                                isExpanded: true,
                                underline: Container(height: 2, color: Theme.of(context).primaryColor),
                              );
                            }
                            return const Center(child: Text('Aucune catégorie trouvée.'));
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // NOUVEAU : Amélioration du bouton "Questions aléatoire"
              GestureDetector(
                onTap: categorieRandom,
                onTapDown: (_) => setState(() => _isPressed = true),
                onTapUp: (_) => setState(() => _isPressed = false),
                onTapCancel: () => setState(() => _isPressed = false),
                child: AnimatedScale(
                  scale: _isPressed ? 0.95 : 1.0,
                  duration: const Duration(milliseconds: 150),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 40),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(15),
                      border: randomQuestion ? Border.all(color: Theme.of(context).primaryColor, width: 2.5) : null,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(_isPressed ? 0.1 : 0.2),
                          blurRadius: _isPressed ? 5 : 10,
                          offset: Offset(0, _isPressed ? 2 : 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(FontAwesomeIcons.shuffle, size: 40, color: randomQuestion ? Theme.of(context).primaryColor : Colors.grey),
                        const SizedBox(height: 8),
                        Text('Questions aléatoires', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // NOUVEAU : Amélioration du bouton "Valider"
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 5,
                ),
                onPressed: () {
                  if (!randomQuestion && selectedCategorieId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veuillez sélectionner une catégorie.')));
                    return;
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
                icon: const Icon(Icons.play_arrow),
                label: const Text('Lancer le QCM', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

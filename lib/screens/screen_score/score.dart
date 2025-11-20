import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:mobil_cds49/models/categorie.dart';
import 'package:mobil_cds49/services/api/gestion_categorie/categorie_api.dart';
import 'package:mobil_cds49/services/api/gestion_score/score_api.dart';
import 'package:mobil_cds49/services/database_service.dart';
import 'package:mobil_cds49/services/gestion_token/token.dart';
import '../../models/score.dart' as score_model;

class ScoreNotifier extends ChangeNotifier {
  List<score_model.Score> _scores = [];
  List<Categorie> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<score_model.Score> get scores => _scores;
  List<Categorie> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setErrorMessage(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> loadAndSyncData(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final dbService = DatabaseService.instance;

      final results = await Future.wait([
        CategorieApi().getCategorie(),
        ScoreApi.getScoresFromServer(),
      ]);

      _categories = results[0] as List<Categorie>;
      final List<score_model.Score> serverScores = results[1] as List<score_model.Score>;

      await dbService.insertBatch(serverScores);

      _scores = await dbService.getScores(userId);

    } catch (e) {
      _errorMessage = "Erreur lors du chargement des scores: $e";
      print("$_errorMessage");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadLocalScores(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _scores = await DatabaseService.instance.getScores(userId);
    } catch (e) {
      _errorMessage = "Erreur lors du chargement des scores locaux: $e";
      print("$_errorMessage");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteScores(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await DatabaseService.instance.deleteScoresForUser(userId);
      _scores = [];
    } catch (e) {
      _errorMessage = "Erreur lors de la suppression des scores: $e";
      print("$_errorMessage");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

class Score extends StatefulWidget {
  final void Function(Widget)? onNavigate;
  const Score({super.key, this.onNavigate});

  @override
  State<Score> createState() => _ScoreState();
}

class _ScoreState extends State<Score> {
  DateTimeRange? _selectedDateRange;
  int? _currentUserId;
  late ScoreNotifier _scoreNotifier;

  @override
  void initState() {
    super.initState();
    _scoreNotifier = Provider.of<ScoreNotifier>(context, listen: false);
    _initializeData();
  }

  Future<void> _initializeData() async {
    _currentUserId = await GestionToken.getUserIdFromToken();
    if (_currentUserId == null) {
      _scoreNotifier.setErrorMessage("Utilisateur non connecté. Impossible de charger les scores.");
      return;
    }

    await _scoreNotifier.loadLocalScores(_currentUserId!); 
    _scoreNotifier.loadAndSyncData(_currentUserId!); 
  }

  void _pickDateRange() async {
    if (_currentUserId == null) return;

    final initialDateRange = _selectedDateRange ??
        DateTimeRange(
          start: DateTime.now().subtract(const Duration(days: 30)),
          end: DateTime.now(),
        );
    final newDateRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 5),
      lastDate: DateTime.now(),
      initialDateRange: initialDateRange,
    );

    if (newDateRange != null) {
      setState(() {
        _selectedDateRange = newDateRange;
      });
    }
  }

  void _deleteAllScores() async {
    if (_currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur: Utilisateur non connecté.')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment effacer tous les scores enregistrés sur cet appareil pour VOTRE compte ? (Les scores du serveur ne seront pas affectés)'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _scoreNotifier.deleteScores(_currentUserId!);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tous VOS scores locaux ont été supprimés.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // CORRIGÉ : Le Scaffold et l'AppBar sont restaurés
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Performances"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: 'Supprimer tous les scores locaux',
            onPressed: _deleteAllScores,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtrer par date',
            onPressed: _pickDateRange,
          ),
          if (_selectedDateRange != null)
            IconButton(
              icon: const Icon(Icons.clear),
              tooltip: 'Effacer le filtre',
              onPressed: () => setState(() => _selectedDateRange = null),
            )
        ],
      ),
      body: Consumer<ScoreNotifier>(
        builder: (context, scoreNotifier, child) {
          if (scoreNotifier.isLoading && scoreNotifier.scores.isEmpty && scoreNotifier.errorMessage == null) {
            return Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: ListView.builder(
                itemCount: 6,
                itemBuilder: (_, __) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: Card(
                    child: ListTile(
                      leading: const CircleAvatar(backgroundColor: Colors.white),
                      title: Container(width: double.infinity, height: 16.0, color: Colors.white),
                      subtitle: Container(width: double.infinity, height: 12.0, color: Colors.white),
                    ),
                  ),
                ),
              ),
            );
          } else if (scoreNotifier.errorMessage != null) {
            return Center(child: Text("Erreur: ${scoreNotifier.errorMessage}", textAlign: TextAlign.center));
          } else if (scoreNotifier.scores.isEmpty) {
            return const Center(child: Text("Aucun score pour le moment."));
          } else {
            List<score_model.Score> scores = scoreNotifier.scores;
            List<Categorie> categories = scoreNotifier.categories;
            final categoryMap = {for (var cat in categories) cat.id: cat.libelle};

            for (var score in scores) {
              if (score.categorieId != null) {
                score.libelleCategorie = categoryMap[score.categorieId];
              }
            }

            if (_selectedDateRange != null) {
              scores = scores.where((score) {
                return score.date.isAfter(_selectedDateRange!.start) &&
                    score.date.isBefore(_selectedDateRange!.end.add(const Duration(days: 1)));
              }).toList();
            }

            final double totalScores = scores.map((s) => s.score).fold(0.0, (sum, item) => sum + item);
            final double totalNbQuestions = scores.map((s) => s.nbQuestions).fold(0.0, (sum, item) => sum + item);

            final double averageScore = totalNbQuestions > 0 ? totalScores / totalNbQuestions : 0.0;
            final double averageScoreOutOf40 = averageScore * 40;

            scores.sort((a, b) => b.score.compareTo(a.score));
            final topThreeScores = scores.take(3).toList();

            return RefreshIndicator(
              onRefresh: () async {
                if (_currentUserId != null) {
                  await scoreNotifier.loadAndSyncData(_currentUserId!);
                }
              },
              child: Column(
                children: [
                  Card(
                    margin: const EdgeInsets.all(12.0),
                    elevation: 5,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bar_chart, color: Theme.of(context).primaryColor, size: 40),
                          const SizedBox(width: 15),
                          Column(
                            children: [
                              Text(
                                'Score Moyen',
                                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                              ),
                              Text(
                                '${averageScoreOutOf40.toStringAsFixed(1)} / 40',
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: scores.length,
                      itemBuilder: (context, index) {
                        final score = scores[index];
                        final rank = scores.indexOf(score);
                        final isTopThree = rank < 3;

                        String subtitleText = 'Date: ${DateFormat('dd/MM/yyyy HH:mm').format(score.date.toLocal())}';
                        if (score.libelleCategorie != null) {
                          subtitleText += '\nCatégorie: ${score.libelleCategorie}';
                        }

                        return Card(
                          color: isTopThree ? Colors.green.shade50 : null,
                          elevation: isTopThree ? 4 : 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: ListTile(
                            leading: isTopThree
                                ? Icon(
                                    Icons.emoji_events,
                                    color: rank == 0 ? Colors.amber : (rank == 1 ? Colors.grey[400] : Colors.brown[300]),
                                    size: 40,
                                  )
                                : CircleAvatar(child: Text('${score.score}')),
                            title: Text(
                              'Score: ${score.score}/${score.nbQuestions}',
                              style: TextStyle(fontWeight: isTopThree ? FontWeight.bold : FontWeight.normal),
                            ),
                            subtitle: Text(subtitleText),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';

class SymptomePage extends StatefulWidget {
  final int idPatient;
  const SymptomePage({super.key, required this.idPatient});

  @override
  State<SymptomePage> createState() => _SymptomePageState();
}

class _SymptomePageState extends State<SymptomePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _intensiteController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _localisationController = TextEditingController();
  final TextEditingController _dureeController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  List<Map<String, dynamic>> _mesSymptomes = [];
  List<Map<String, dynamic>> _medecins = [];
  bool _isLoading = true;
  bool _envoyerAuMedecin = false;
  int? _selectedMedecinId;
  DateTime _selectedDate = DateTime.now();

  // Intensités disponibles
  final List<String> _intensites = [
    'Faible',
    'Modérée',
    'Intense',
    'Très intense'
  ];

  // Localisations courantes
  final List<String> _localisations = [
    'Tête',
    'Cou',
    'Dos',
    'Poitrine',
    'Abdomen',
    'Bras',
    'Jambe',
    'Généralisé'
  ];

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
    _dateController.text = DateFormat('dd/MM/yyyy').format(_selectedDate);
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _intensiteController.dispose();
    _dateController.dispose();
    _localisationController.dispose();
    _dureeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _chargerDonnees() async {
    try {
      // Charger les symptômes existants
      final Database db = await DBHelper.database;
      final symptomes = await db.query(
        'symptomes',
        where: 'patient_id = ?',
        whereArgs: [widget.idPatient],
        orderBy: 'date_debut DESC',
      );

      // Charger les médecins disponibles
      final medecins = await db.query(
        'medecins',
        where: 'accepte_nouveaux_patients = ?',
        whereArgs: [1],
        orderBy: 'nom ASC',
      );

      setState(() {
        _mesSymptomes = symptomes;
        _medecins = medecins;
        _isLoading = false;
      });
    } catch (e) {
      print('Erreur chargement: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF006699),
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _enregistrerSymptome() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final Database db = await DBHelper.database;
      
      final symptomeData = {
        'patient_id': widget.idPatient,
        'description': _descriptionController.text.trim(),
        'intensite': _intensiteController.text,
        'localisation': _localisationController.text.isNotEmpty 
            ? _localisationController.text 
            : null,
        'date_debut': _selectedDate.toIso8601String(),
        'duree': _dureeController.text.isNotEmpty 
            ? _dureeController.text 
            : null,
        'notes': _notesController.text.isNotEmpty 
            ? _notesController.text 
            : null,
        'statut': 'en_attente',
        'envoye_au_medecin': _envoyerAuMedecin ? 1 : 0,
        'medecin_id': _envoyerAuMedecin && _selectedMedecinId != null 
            ? _selectedMedecinId 
            : null,
        'date_creation': DateTime.now().toIso8601String(),
      };

      final _ = await db.insert('symptomes', symptomeData);

      // Si envoyé au médecin, créer une notification
      if (_envoyerAuMedecin && _selectedMedecinId != null) {
        await db.insert('notifications', {
          'patient_id': widget.idPatient,
          'medecin_id': _selectedMedecinId,
          'type': 'symptome',
          'titre': 'Nouveau symptôme signalé',
          'message': 'Le patient a signalé un nouveau symptôme: ${_descriptionController.text.trim()}',
          'lu': 0,
          'date_creation': DateTime.now().toIso8601String(),
        });
      }

      // Recharger la liste
      await _chargerDonnees();

      // Réinitialiser le formulaire
      _formKey.currentState!.reset();
      _descriptionController.clear();
      _intensiteController.clear();
      _localisationController.clear();
      _dureeController.clear();
      _notesController.clear();
      _selectedDate = DateTime.now();
      _dateController.text = DateFormat('dd/MM/yyyy').format(_selectedDate);
      _envoyerAuMedecin = false;
      _selectedMedecinId = null;

      // Afficher message de succès
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _envoyerAuMedecin 
                ? 'Symptôme enregistré et envoyé au médecin !'
                : 'Symptôme enregistré avec succès !',
          ),
          backgroundColor: Colors.green,
        ),
      );

    } catch (e) {
      print('Erreur enregistrement: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de l\'enregistrement'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildFormulaireSymptome() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Décrivez votre symptôme',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Renseignez tous les détails pour aider votre médecin',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 24),

          // Description du symptôme
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Description du symptôme *',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.description),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Veuillez décrire votre symptôme';
              }
              if (value.length < 10) {
                return 'La description doit contenir au moins 10 caractères';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Intensité
          DropdownButtonFormField<String>(
            value: _intensiteController.text.isNotEmpty 
                ? _intensiteController.text 
                : null,
            decoration: InputDecoration(
              labelText: 'Intensité *',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.speed),
            ),
            items: _intensites.map((intensite) {
              return DropdownMenuItem(
                value: intensite,
                child: Text(intensite),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _intensiteController.text = value!;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Veuillez sélectionner l\'intensité';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Localisation
          DropdownButtonFormField<String>(
            value: _localisationController.text.isNotEmpty 
                ? _localisationController.text 
                : null,
            decoration: InputDecoration(
              labelText: 'Localisation',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.location_on),
            ),
            items: _localisations.map((localisation) {
              return DropdownMenuItem(
                value: localisation,
                child: Text(localisation),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _localisationController.text = value!;
              });
            },
            hint: const Text('Sélectionnez la zone'),
          ),
          const SizedBox(height: 16),

          // Date d'apparition
          TextFormField(
            controller: _dateController,
            readOnly: true,
            decoration: InputDecoration(
              labelText: 'Date d\'apparition *',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.calendar_today),
              suffixIcon: IconButton(
                icon: const Icon(Icons.calendar_month),
                onPressed: () => _selectDate(context),
              ),
            ),
            onTap: () => _selectDate(context),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Veuillez sélectionner une date';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Durée
          TextFormField(
            controller: _dureeController,
            decoration: InputDecoration(
              labelText: 'Durée (ex: 3 jours, 2 heures)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.timer),
            ),
          ),
          const SizedBox(height: 16),

          // Notes supplémentaires
          TextFormField(
            controller: _notesController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Notes supplémentaires',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.note),
            ),
          ),
          const SizedBox(height: 24),

          // Envoyer au médecin
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: _envoyerAuMedecin,
                        onChanged: (value) {
                          setState(() {
                            _envoyerAuMedecin = value!;
                            if (!value) {
                              _selectedMedecinId = null;
                            }
                          });
                        },
                        activeColor: const Color(0xFF006699),
                      ),
                      const Text(
                        'Envoyer ce symptôme à mon médecin',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (_envoyerAuMedecin) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Sélectionnez le médecin à qui envoyer ce symptôme :',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_medecins.isEmpty)
                      const Text(
                        'Aucun médecin disponible',
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      ..._medecins.map((medecin) {
                        return RadioListTile<int>(
                          title: Text(
                            '${medecin['nom']} - ${medecin['specialite']}',
                            style: const TextStyle(fontSize: 14),
                          ),
                          value: medecin['id'] as int,
                          groupValue: _selectedMedecinId,
                          onChanged: (value) {
                            setState(() {
                              _selectedMedecinId = value;
                            });
                          },
                        );
                      }).toList(),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Bouton d'enregistrement
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _enregistrerSymptome,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF006699),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Enregistrer le symptôme',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListeSymptomes() {
    if (_mesSymptomes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.health_and_safety_outlined,
              size: 80,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucun symptôme enregistré',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ajoutez votre premier symptôme ci-dessus',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _mesSymptomes.length,
      itemBuilder: (context, index) {
        final symptome = _mesSymptomes[index];
        final date = DateTime.parse(symptome['date_debut']);
        final envoye = symptome['envoye_au_medecin'] == 1;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('dd MMM yyyy').format(date),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    if (envoye)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF006699).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.send,
                              size: 14,
                              color: Color(0xFF006699),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Envoyé',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF006699),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  symptome['description'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildInfoChip(
                      icon: Icons.speed,
                      text: symptome['intensite'],
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    if (symptome['localisation'] != null)
                      _buildInfoChip(
                        icon: Icons.location_on,
                        text: symptome['localisation'],
                        color: Colors.blue,
                      ),
                    const SizedBox(width: 8),
                    _buildInfoChip(
                      icon: Icons.access_time,
                      text: symptome['statut'] == 'en_attente' 
                          ? 'En attente' 
                          : symptome['statut'],
                      color: symptome['statut'] == 'traite' 
                          ? Colors.green 
                          : Colors.grey,
                    ),
                  ],
                ),
                if (symptome['notes'] != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      symptome['notes'],
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 100,
                  floating: false,
                  pinned: true,
                  backgroundColor: const Color(0xFF006699),
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text(
                      'Mes symptômes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF006699),
                            Color(0xFF3399CC),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Formulaire d'ajout
                      _buildFormulaireSymptome(),
                      
                      const SizedBox(height: 32),
                      
                      // Titre historique
                      const Text(
                        'Historique des symptômes',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Liste des symptômes
                      _buildListeSymptomes(),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }
}
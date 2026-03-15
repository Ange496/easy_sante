import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';

class AntecedentPage extends StatefulWidget {
  final int idPatient;
  const AntecedentPage({super.key, required this.idPatient});

  @override
  State<AntecedentPage> createState() => _AntecedentPageState();
}

class _AntecedentPageState extends State<AntecedentPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _typeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _medicamentsController = TextEditingController();
  final TextEditingController _medecinController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  List<Map<String, dynamic>> _mesAntecedents = [];
  List<Map<String, dynamic>> _medecins = [];
  bool _isLoading = true;
  bool _envoyerAuMedecin = false;
  int? _selectedMedecinId;
  DateTime _selectedDate = DateTime.now();
  String? _criticite;

  // Types d'antécédents
  final List<String> _types = [
    'Allergie',
    'Chirurgie',
    'Maladie chronique',
    'Hospitalisation',
    'Accident',
    'Traitement long terme',
    'Vaccination',
    'Antécédent familial',
    'Autre'
  ];

  // Niveaux de criticité
  final List<Map<String, dynamic>> _criticites = [
    {'value': 'faible', 'label': 'Faible', 'color': Colors.green},
    {'value': 'moderee', 'label': 'Modérée', 'color': Colors.orange},
    {'value': 'elevee', 'label': 'Élevée', 'color': Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
    _dateController.text = DateFormat('dd/MM/yyyy').format(_selectedDate);
  }

  @override
  void dispose() {
    _typeController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    _medicamentsController.dispose();
    _medecinController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _chargerDonnees() async {
    try {
      final Database db = await DBHelper.database;
      
      // Charger les antécédents
      final antecedents = await db.query(
        'antecedents',
        where: 'patient_id = ?',
        whereArgs: [widget.idPatient],
        orderBy: 'date DESC',
      );

      // Charger les médecins
      final medecins = await db.query(
        'medecins',
        where: 'accepte_nouveaux_patients = ?',
        whereArgs: [1],
        orderBy: 'nom ASC',
      );

      setState(() {
        _mesAntecedents = antecedents;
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
      firstDate: DateTime(1900),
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

  Future<void> _enregistrerAntecedent() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final Database db = await DBHelper.database;
      
      final antecedentData = {
        'patient_id': widget.idPatient,
        'type': _typeController.text,
        'description': _descriptionController.text.trim(),
        'criticite': _criticite,
        'date': _selectedDate.toIso8601String(),
        'medicaments': _medicamentsController.text.isNotEmpty 
            ? _medicamentsController.text 
            : null,
        'medecin_traitant': _medecinController.text.isNotEmpty 
            ? _medecinController.text 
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

      final id = await db.insert('antecedents', antecedentData);

      // Si envoyé au médecin, créer une notification
      if (_envoyerAuMedecin && _selectedMedecinId != null) {
        await db.insert('notifications', {
          'patient_id': widget.idPatient,
          'medecin_id': _selectedMedecinId,
          'type': 'antecedent',
          'titre': 'Nouvel antécédent déclaré',
          'message': 'Le patient a déclaré un nouvel antécédent: ${_typeController.text}',
          'lu': 0,
          'date_creation': DateTime.now().toIso8601String(),
        });
      }

      // Recharger la liste
      await _chargerDonnees();

      // Réinitialiser le formulaire
      _formKey.currentState!.reset();
      _typeController.clear();
      _descriptionController.clear();
      _medicamentsController.clear();
      _medecinController.clear();
      _notesController.clear();
      _criticite = null;
      _selectedDate = DateTime.now();
      _dateController.text = DateFormat('dd/MM/yyyy').format(_selectedDate);
      _envoyerAuMedecin = false;
      _selectedMedecinId = null;

      // Afficher message de succès
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _envoyerAuMedecin 
                ? 'Antécédent enregistré et envoyé au médecin !'
                : 'Antécédent enregistré avec succès !',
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

  Future<void> _supprimerAntecedent(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer cet antécédent ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final Database db = await DBHelper.database;
        await db.delete(
          'antecedents',
          where: 'id = ?',
          whereArgs: [id],
        );

        await _chargerDonnees();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Antécédent supprimé avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        print('Erreur suppression: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la suppression'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildFormulaireAntecedent() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ajouter un antécédent médical',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Partagez votre historique médical avec votre médecin',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 24),

          // Type d'antécédent
          DropdownButtonFormField<String>(
            value: _typeController.text.isNotEmpty ? _typeController.text : null,
            decoration: InputDecoration(
              labelText: 'Type d\'antécédent *',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.category),
            ),
            items: _types.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(type),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _typeController.text = value!;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Veuillez sélectionner un type';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Description
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Description détaillée *',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.description),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Veuillez décrire l\'antécédent';
              }
              if (value.length < 10) {
                return 'La description doit contenir au moins 10 caractères';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Criticité
        DropdownButtonFormField<String>(
  value: _criticite,
  decoration: InputDecoration(
    labelText: 'Criticité',
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    prefixIcon: const Icon(Icons.warning),
  ),
  hint: const Text('Sélectionnez la criticité'),

  items: _criticites.map<DropdownMenuItem<String>>((crit) {
    return DropdownMenuItem<String>(
      value: crit['value'] as String,
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: crit['color'] as Color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(crit['label'] as String),
        ],
      ),
    );
  }).toList(),

  onChanged: (String? value) {
    setState(() {
      _criticite = value;
    });
  },
),


          // Date
          TextFormField(
            controller: _dateController,
            readOnly: true,
            decoration: InputDecoration(
              labelText: 'Date de début',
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
          ),
          const SizedBox(height: 16),

          // Médicaments associés
          TextFormField(
            controller: _medicamentsController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Médicaments associés',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.medication),
            ),
          ),
          const SizedBox(height: 16),

          // Médecin traitant
          TextFormField(
            controller: _medecinController,
            decoration: InputDecoration(
              labelText: 'Médecin traitant',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 16),

          // Notes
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
                        'Envoyer cet antécédent à mon médecin',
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
                      'Sélectionnez le médecin à qui envoyer cet antécédent :',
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
              onPressed: _enregistrerAntecedent,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF006699),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Enregistrer l\'antécédent',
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

  Widget _buildListeAntecedents() {
    if (_mesAntecedents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history_outlined,
              size: 80,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucun antécédent enregistré',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ajoutez votre premier antécédent ci-dessus',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _mesAntecedents.length,
      itemBuilder: (context, index) {
        final antecedent = _mesAntecedents[index];
        final date = antecedent['date'] != null 
            ? DateTime.parse(antecedent['date']) 
            : null;
        final envoye = antecedent['envoye_au_medecin'] == 1;
        final statut = antecedent['statut'];
        
        Color getCriticiteColor(String? criticite) {
          switch (criticite) {
            case 'elevee': return Colors.red;
            case 'moderee': return Colors.orange;
            case 'faible': return Colors.green;
            default: return Colors.grey;
          }
        }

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
                      antecedent['type'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF333333),
                      ),
                    ),
                    PopupMenuButton<String>(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 20),
                              SizedBox(width: 8),
                              Text('Modifier'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 20, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Supprimer', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'delete') {
                          _supprimerAntecedent(antecedent['id']);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  antecedent['description'],
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF555555),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (date != null)
                      _buildInfoChip(
                        icon: Icons.calendar_today,
                        text: DateFormat('dd/MM/yyyy').format(date),
                        color: Colors.blue,
                      ),
                    if (antecedent['criticite'] != null)
                      _buildInfoChip(
                        icon: Icons.warning,
                        text: antecedent['criticite'] == 'elevee' 
                            ? 'Criticité élevée' 
                            : antecedent['criticite'] == 'moderee' 
                                ? 'Criticité modérée' 
                                : 'Criticité faible',
                        color: getCriticiteColor(antecedent['criticite']),
                      ),
                    if (envoye)
                      _buildInfoChip(
                        icon: Icons.send,
                        text: 'Envoyé',
                        color: const Color(0xFF006699),
                      ),
                    _buildInfoChip(
                      icon: Icons.verified,
                      text: statut == 'valide' 
                          ? 'Validé' 
                          : statut == 'en_attente' 
                              ? 'En attente' 
                              : 'À vérifier',
                      color: statut == 'valide' 
                          ? Colors.green 
                          : statut == 'en_attente' 
                              ? Colors.orange 
                              : Colors.grey,
                    ),
                  ],
                ),
                if (antecedent['medicaments'] != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.withOpacity(0.1)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.medication,
                          size: 16,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Médicaments: ${antecedent['medicaments']}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (antecedent['medecin_traitant'] != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.person,
                        size: 16,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Médecin: ${antecedent['medecin_traitant']}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
                if (antecedent['notes'] != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      antecedent['notes'],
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
                  expandedHeight: 120,
                  floating: false,
                  pinned: true,
                  backgroundColor: const Color(0xFF006699),
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text(
                      'Mes antécédents',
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
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              '${_mesAntecedents.length} antécédent${_mesAntecedents.length > 1 ? 's' : ''}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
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
                      _buildFormulaireAntecedent(),
                      
                      const SizedBox(height: 32),
                      
                      // Titre historique
                      const Text(
                        'Historique des antécédents',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Vos antécédents médicaux partagés avec votre médecin',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Liste des antécédents
                      _buildListeAntecedents(),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }
}
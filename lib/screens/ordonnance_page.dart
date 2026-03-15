import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:typed_data';

class OrdonnancePage extends StatefulWidget {
  final int idPatient;
  const OrdonnancePage({super.key, required this.idPatient});

  @override
  State<OrdonnancePage> createState() => _OrdonnancePageState();
}

class _OrdonnancePageState extends State<OrdonnancePage> {
  List<Map<String, dynamic>> _ordonnances = [];
  bool _isLoading = true;
  String _patientName = "Jean Dupont"; // À remplacer par les données réelles
  String _patientInfo = "35 ans, Groupe sanguin: O+";
  Ordonnance? _selectedOrdonnance;

  @override
  void initState() {
    super.initState();
    _loadOrdonnances();
  }

  Future<void> _loadOrdonnances() async {
    // Simulation de chargement depuis une API ou base de données
    await Future.delayed(const Duration(seconds: 1));

    List<Map<String, dynamic>> sampleData = [
      {
        'id': 1,
        'date': DateTime.now().subtract(const Duration(days: 2)),
        'medecin': 'Dr. Henry',
        'specialite': 'Cardiologue',
        'etablissement': 'Hôpital Saint-Louis',
        'medicaments': [
          {
            'nom': 'Amoxicilline',
            'posologie': '500mg',
            'duree': '7 jours',
            'frequence': '3 fois par jour',
            'instructions': 'Avant les repas'
          },
          {
            'nom': 'Paracétamol',
            'posologie': '1g',
            'duree': '5 jours',
            'frequence': 'Si douleur',
            'instructions': 'Maximum 3g par jour'
          }
        ],
        'instructions': 'Repos conseillé pendant 3 jours. Contrôle dans 1 semaine.',
        'statut': 'active',
        'signature': true,
        'code_qr': 'ORD123456'
      },
      {
        'id': 2,
        'date': DateTime.now().subtract(const Duration(days: 15)),
        'medecin': 'Dr. Sophie',
        'specialite': 'Dermatologue',
        'etablissement': 'Clinique du Parc',
        'medicaments': [
          {
            'nom': 'Crème Hydrocortisone',
            'posologie': '1%',
            'duree': '10 jours',
            'frequence': '2 fois par jour',
            'instructions': 'Appliquer sur les zones affectées'
          }
        ],
        'instructions': 'Éviter l\'exposition au soleil pendant le traitement.',
        'statut': 'terminee',
        'signature': true,
        'code_qr': 'ORD789012'
      },
      {
        'id': 3,
        'date': DateTime.now().subtract(const Duration(days: 30)),
        'medecin': 'Dr. Laure',
        'specialite': 'Généraliste',
        'etablissement': 'Cabinet Médical Central',
        'medicaments': [
          {
            'nom': 'Vitamine D',
            'posologie': '1000 UI',
            'duree': '30 jours',
            'frequence': '1 fois par jour',
            'instructions': 'Le matin'
          },
          {
            'nom': 'Oméprazole',
            'posologie': '20mg',
            'duree': '14 jours',
            'frequence': '1 fois par jour',
            'instructions': 'Avant le petit déjeuner'
          }
        ],
        'instructions': 'Suivi dans 1 mois.',
        'statut': 'expiree',
        'signature': true,
        'code_qr': 'ORD345678'
      }
    ];

    setState(() {
      _ordonnances = sampleData;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Ordonnances"),
        backgroundColor: Colors.blue[800],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportAllOrdonnances,
            tooltip: 'Exporter toutes les ordonnances',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // En-tête patient
                _buildPatientHeader(),
                
                // Statistiques
                _buildStatsCard(),
                
                // Liste des ordonnances
                Expanded(
                  child: _ordonnances.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _ordonnances.length,
                          itemBuilder: (context, index) {
                            return _buildOrdonnanceCard(_ordonnances[index]);
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showScanner,
        backgroundColor: Colors.blue[800],
        child: const Icon(Icons.qr_code_scanner, color: Colors.white),
        tooltip: 'Scanner une ordonnance',
      ),
    );
  }

  Widget _buildPatientHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: Colors.blue,
            child: Icon(Icons.person, size: 30, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _patientName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _patientInfo,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  "ID Patient: ${widget.idPatient}",
                  style: TextStyle(
                    color: Colors.blue[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.medical_services, color: Colors.green),
            onPressed: _showPharmaciesProches,
            tooltip: 'Pharmacies à proximité',
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    int activeCount = _ordonnances
        .where((ord) => ord['statut'] == 'active')
        .length;
    int totalCount = _ordonnances.length;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.description,
            value: totalCount.toString(),
            label: 'Ordonnances',
            color: Colors.blue,
          ),
          _buildStatItem(
            icon: Icons.medical_services,
            value: activeCount.toString(),
            label: 'Actives',
            color: Colors.green,
          ),
          _buildStatItem(
            icon: Icons.history,
            value: '${_getAverageMedicaments()}',
            label: 'Médicaments/mois',
            color: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildOrdonnanceCard(Map<String, dynamic> ordonnance) {
    Color statusColor = _getStatusColor(ordonnance['statut']);
    IconData statusIcon = _getStatusIcon(ordonnance['statut']);
    String formattedDate = DateFormat('dd/MM/yyyy').format(ordonnance['date']);
    
    int medicamentCount = (ordonnance['medicaments'] as List).length;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showOrdonnanceDetails(ordonnance),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ordonnance['medecin'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        ordonnance['specialite'],
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor),
                    ),
                    child: Row(
                      children: [
                        Icon(statusIcon, size: 14, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          _getStatusText(ordonnance['statut']),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Informations
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    formattedDate,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.local_hospital, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      ordonnance['etablissement'],
                      style: TextStyle(color: Colors.grey[600]),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Médicaments
              Row(
                children: [
                  Icon(Icons.medication, size: 16, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    '$medicamentCount médicament${medicamentCount > 1 ? 's' : ''}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Liste rapide des médicaments
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: (ordonnance['medicaments'] as List)
                    .take(2)
                    .map<Widget>((med) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            '• ${med['nom']} - ${med['posologie']}',
                            style: TextStyle(color: Colors.grey[700]),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
              ),
              if (medicamentCount > 2)
                Text(
                  '... et ${medicamentCount - 2} autre(s)',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              
              const SizedBox(height: 12),
              
              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.visibility, size: 20),
                    onPressed: () => _showOrdonnanceDetails(ordonnance),
                    tooltip: 'Voir détails',
                  ),
                  IconButton(
                    icon: const Icon(Icons.print, size: 20),
                    onPressed: () => _printOrdonnance(ordonnance),
                    tooltip: 'Imprimer',
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, size: 20),
                    onPressed: () => _shareOrdonnance(ordonnance),
                    tooltip: 'Partager',
                  ),
                  if (ordonnance['statut'] == 'active')
                    IconButton(
                      icon: const Icon(Icons.local_pharmacy, size: 20),
                      onPressed: () => _commanderMedicaments(ordonnance),
                      tooltip: 'Commander en pharmacie',
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/no_prescription.png', // Ajouter cette image dans vos assets
            height: 150,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 20),
          const Text(
            'Aucune ordonnance disponible',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Vos ordonnances apparaîtront ici\naprès consultation médicale',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadOrdonnances,
            icon: const Icon(Icons.refresh),
            label: const Text('Actualiser'),
          ),
        ],
      ),
    );
  }

  void _showOrdonnanceDetails(Map<String, dynamic> ordonnance) {
    setState(() {
      _selectedOrdonnance = Ordonnance.fromMap(ordonnance);
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return _buildOrdonnanceDetailSheet();
      },
    );
  }

  Widget _buildOrdonnanceDetailSheet() {
    if (_selectedOrdonnance == null) return Container();

    return Container(
      padding: const EdgeInsets.all(20),
      height: MediaQuery.of(context).size.height * 0.9,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // En-tête
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ordonnance #${_selectedOrdonnance!.codeQR}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    DateFormat('dd MMMM yyyy').format(_selectedOrdonnance!.date),
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(_selectedOrdonnance!.statut)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getStatusColor(_selectedOrdonnance!.statut),
                  ),
                ),
                child: Text(
                  _getStatusText(_selectedOrdonnance!.statut),
                  style: TextStyle(
                    color: _getStatusColor(_selectedOrdonnance!.statut),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          const Divider(),
          
          // Informations médecin
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.blue,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(
              _selectedOrdonnance!.medecin,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_selectedOrdonnance!.specialite),
                Text(_selectedOrdonnance!.etablissement),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Médicaments
          const Text(
            'MÉDICAMENTS PRESCRITS',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 10),
          
          ..._selectedOrdonnance!.medicaments.map((medicament) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.medication, color: Colors.blue),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            medicament.nom,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow('Posologie:', medicament.posologie),
                    _buildInfoRow('Durée:', medicament.duree),
                    _buildInfoRow('Fréquence:', medicament.frequence),
                    if (medicament.instructions.isNotEmpty)
                      _buildInfoRow('Instructions:', medicament.instructions),
                  ],
                ),
              ),
            );
          }).toList(),
          
          const SizedBox(height: 20),
          
          // Instructions générales
          if (_selectedOrdonnance!.instructions.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'INSTRUCTIONS MÉDICALES',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.yellow[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.yellow),
                  ),
                  child: Text(_selectedOrdonnance!.instructions),
                ),
              ],
            ),
          
          const Spacer(),
          
          // Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton.icon(
                onPressed: () => _printOrdonnance(_selectedOrdonnance!.toMap()),
                icon: const Icon(Icons.print),
                label: const Text('Imprimer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _commanderMedicaments(_selectedOrdonnance!.toMap()),
                icon: const Icon(Icons.shopping_cart),
                label: const Text('Commander'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  // Méthodes utilitaires
  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'terminee':
        return Colors.blue;
      case 'expiree':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'active':
        return Icons.check_circle;
      case 'terminee':
        return Icons.history;
      case 'expiree':
        return Icons.warning;
      default:
        return Icons.help;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'active':
        return 'Active';
      case 'terminee':
        return 'Terminée';
      case 'expiree':
        return 'Expirée';
      default:
        return 'Inconnu';
    }
  }

  int _getAverageMedicaments() {
    if (_ordonnances.isEmpty) return 0;
    int total = 0;
    for (var ord in _ordonnances) {
      total += (ord['medicaments'] as List).length;
    }
    return total ~/ _ordonnances.length;
  }

  // Actions
  Future<void> _printOrdonnance(Map<String, dynamic> ordonnance) async {
    try {
      final pdf = await _generatePDF(ordonnance);
      await Printing.layoutPdf(
        onLayout: (format) => pdf,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'impression: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _shareOrdonnance(Map<String, dynamic> ordonnance) async {
    try {
      final pdf = await _generatePDF(ordonnance);
      final tempFile = await _savePDFToFile(pdf, ordonnance['code_qr']);
      
      await Share.shareXFiles(
        [XFile(tempFile.path)],
        text: 'Ordonnance médicale - ${ordonnance['medecin']}',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors du partage: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _commanderMedicaments(Map<String, dynamic> ordonnance) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Commander les médicaments'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Choisissez une option:'),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.local_pharmacy, color: Colors.green),
              title: const Text('Pharmacie à proximité'),
              subtitle: const Text('Trouver une pharmacie ouverte'),
              onTap: () {
                Navigator.pop(context);
                _showPharmaciesProches();
              },
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart, color: Colors.blue),
              title: const Text('Pharmacie en ligne'),
              subtitle: const Text('Commander en ligne'),
              onTap: () {
                Navigator.pop(context);
                _openPharmacieEnLigne();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delivery_dining, color: Colors.orange),
              title: const Text('Livraison à domicile'),
              subtitle: const Text('Se faire livrer'),
              onTap: () {
                Navigator.pop(context);
                _organiserLivraison();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showScanner() async {
    // Implémenter le scanner QR pour ajouter des ordonnances
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Scanner d\'ordonnance (à implémenter)'),
      ),
    );
  }

  Future<void> _showPharmaciesProches() async {
    const url = 'https://www.google.com/maps/search/pharmacie+de+garde';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  Future<void> _openPharmacieEnLigne() async {
    const url = 'https://www.pharmacie-en-ligne.fr';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  Future<void> _organiserLivraison() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Livraison à domicile'),
        content: const Text('Cette fonctionnalité sera bientôt disponible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportAllOrdonnances() async {
    // Exporter toutes les ordonnances en PDF
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exporter les ordonnances'),
        content: const Text('Générer un PDF avec toutes vos ordonnances?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // Implémenter l'export PDF de toutes les ordonnances
            },
            child: const Text('Exporter'),
          ),
        ],
      ),
    );
  }

  // Génération PDF
  Future<Uint8List> _generatePDF(Map<String, dynamic> ordonnance) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text('ORDONNANCE MÉDICALE',
                    style: pw.TextStyle(fontSize: 24)),
              ),
              pw.SizedBox(height: 20),
              // Ajouter le contenu de l'ordonnance
            ],
          );
        },
      ),
    );
    
    return pdf.save();
  }

  Future<File> _savePDFToFile(Uint8List pdfBytes, String filename) async {
    // Implémenter la sauvegarde du fichier
    throw UnimplementedError();
  }
}

// Modèle de données
class Ordonnance {
  final int id;
  final DateTime date;
  final String medecin;
  final String specialite;
  final String etablissement;
  final List<Medicament> medicaments;
  final String instructions;
  final String statut;
  final bool signature;
  final String codeQR;

  Ordonnance({
    required this.id,
    required this.date,
    required this.medecin,
    required this.specialite,
    required this.etablissement,
    required this.medicaments,
    required this.instructions,
    required this.statut,
    required this.signature,
    required this.codeQR,
  });

  factory Ordonnance.fromMap(Map<String, dynamic> map) {
    return Ordonnance(
      id: map['id'],
      date: map['date'],
      medecin: map['medecin'],
      specialite: map['specialite'],
      etablissement: map['etablissement'],
      medicaments: (map['medicaments'] as List)
          .map((m) => Medicament.fromMap(m))
          .toList(),
      instructions: map['instructions'],
      statut: map['statut'],
      signature: map['signature'],
      codeQR: map['code_qr'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'medecin': medecin,
      'specialite': specialite,
      'etablissement': etablissement,
      'medicaments': medicaments.map((m) => m.toMap()).toList(),
      'instructions': instructions,
      'statut': statut,
      'signature': signature,
      'code_qr': codeQR,
    };
  }
}

class Medicament {
  final String nom;
  final String posologie;
  final String duree;
  final String frequence;
  final String instructions;

  Medicament({
    required this.nom,
    required this.posologie,
    required this.duree,
    required this.frequence,
    required this.instructions,
  });

  factory Medicament.fromMap(Map<String, dynamic> map) {
    return Medicament(
      nom: map['nom'],
      posologie: map['posologie'],
      duree: map['duree'],
      frequence: map['frequence'],
      instructions: map['instructions'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'posologie': posologie,
      'duree': duree,
      'frequence': frequence,
      'instructions': instructions,
    };
  }
}
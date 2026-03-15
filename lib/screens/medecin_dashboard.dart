import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../screens/patient_list_page.dart';

class MedecinDashboard extends StatefulWidget {
  final Map<String, dynamic> user;
  const MedecinDashboard(this.user, {super.key});

  @override
  State<MedecinDashboard> createState() => _MedecinDashboardState();
}

class _MedecinDashboardState extends State<MedecinDashboard> {
  int _selectedIndex = 0;
  final List<Map<String, dynamic>> _patientsAvecRendezVous = [];
  final List<Map<String, dynamic>> _patientsEnAttente = [];
  List<Map<String, dynamic>> _ordonnances = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    // Simulation de chargement des données
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _patientsAvecRendezVous.addAll([
        {
          'id': 1,
          'nom': 'Kofi Ange',
          'age': 35,
          'heure': '09:30',
          'statut': 'en_attente',
          'symptomes': 'Fièvre, toux, fatigue',
          'antecedents': ['Hypertension', 'Allergie pénicilline'],
        },
        {
          'id': 2,
          'nom': 'Koussi Martin',
          'age': 42,
          'heure': '10:15',
          'statut': 'en_cours',
          'symptomes': 'Douleurs abdominales',
          'antecedents': ['Diabète type 2'],
        },
        {
          'id': 3,
          'nom': 'Djein junior',
          'age': 28,
          'heure': '11:00',
          'statut': 'confirme',
          'symptomes': 'Maux de tête persistants',
          'antecedents': ['Migraines chroniques'],
        },
      ]);

      _patientsEnAttente.addAll([
        {
          'id': 4,
          'nom': 'Kouakou Bernard',
          'age': 31,
          'urgence': 'élevée',
          'symptomes': 'Essoufflement, douleur thoracique',
          'depuis': '2 heures',
        },
        {
          'id': 5,
          'nom': 'Thomas',
          'age': 55,
          'urgence': 'moyenne',
          'symptomes': 'Vertiges, nausées',
          'depuis': '4 heures',
        },
      ]);

      _ordonnances.addAll([
        {
          'id': 1,
          'patient': 'Jean Dylan',
          'date': DateTime.now().subtract(const Duration(days: 1)),
          'statut': 'émise',
          'medicaments': ['Amoxicilline', 'Paracétamol'],
        },
        {
          'id': 2,
          'patient': 'Marie Elvyra',
          'date': DateTime.now().subtract(const Duration(days: 3)),
          'statut': 'validée',
          'medicaments': ['Oméprazole', 'Antispasmodique'],
        },
      ]);

      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Espace Médecin"),
        backgroundColor: Colors.blue[800],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: _showNotifications,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettings,
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: _ajouterRendezVous,
              backgroundColor: Colors.blue[800],
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(
              "Dr. ${widget.user['nom']}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(
              widget.user['specialite'] ?? 'Médecin généraliste',
              style: const TextStyle(fontSize: 14),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                widget.user['nom'][0],
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            decoration: BoxDecoration(color: Colors.blue[800]),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.blue),
            title: const Text('Tableau de bord'),
            selected: _selectedIndex == 0,
            onTap: () {
              setState(() => _selectedIndex = 0);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.people, color: Colors.green),
            title: const Text('Patients'),
            selected: _selectedIndex == 1,
            onTap: () {
              setState(() => _selectedIndex = 1);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today, color: Colors.orange),
            title: const Text('Calendrier'),
            selected: _selectedIndex == 2,
            onTap: () {
              setState(() => _selectedIndex = 2);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.description, color: Colors.purple),
            title: const Text('Ordonnances'),
            selected: _selectedIndex == 3,
            onTap: () {
              setState(() => _selectedIndex = 3);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart, color: Colors.red),
            title: const Text('Statistiques'),
            selected: _selectedIndex == 4,
            onTap: () {
              setState(() => _selectedIndex = 4);
              Navigator.pop(context);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.grey),
            title: const Text('Déconnexion'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return _buildPatientsPage();
      case 2:
        return _buildCalendarPage();
      case 3:
        return _buildOrdonnancesPage();
      case 4:
        return _buildStatisticsPage();
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bonjour et statistiques rapides
          _buildWelcomeCard(),
          const SizedBox(height: 20),

          // Section urgences
          _buildUrgencesSection(),
          const SizedBox(height: 20),

          // Rendez-vous du jour
          _buildTodaysAppointments(),
          const SizedBox(height: 20),

          // Actions rapides
          _buildQuickActions(),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bonjour Dr. ${widget.user['nom']}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Voici votre tableau de bord pour aujourd\'hui',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard(
                  icon: Icons.people,
                  value: _patientsAvecRendezVous.length.toString(),
                  label: 'Patients aujourd\'hui',
                  color: Colors.blue,
                ),
                _buildStatCard(
                  icon: Icons.access_time,
                  value: _patientsEnAttente.length.toString(),
                  label: 'En attente',
                  color: Colors.orange,
                ),
                _buildStatCard(
                  icon: Icons.check_circle,
                  value: '${_patientsAvecRendezVous.where((p) => p['statut'] == 'termine').length}',
                  label: 'Consultés',
                  color: Colors.green,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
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
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildUrgencesSection() {
    if (_patientsEnAttente.isEmpty) {
      return Container();
    }

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: Colors.red[700]),
                const SizedBox(width: 8),
                const Text(
                  'Cas urgents',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ..._patientsEnAttente.map((patient) {
              Color urgencyColor = patient['urgence'] == 'élevée'
                  ? Colors.red
                  : patient['urgence'] == 'moyenne'
                      ? Colors.orange
                      : Colors.yellow;

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: urgencyColor.withOpacity(0.1),
                  child: Icon(
                    Icons.person,
                    color: urgencyColor,
                  ),
                ),
                title: Text(patient['nom']),
                subtitle: Text(
                  patient['symptomes'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Chip(
                  label: Text(
                    patient['urgence'] == 'élevée'
                        ? 'URGENT'
                        : patient['urgence'] == 'moyenne'
                            ? 'MOYEN'
                            : 'FAIBLE',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: urgencyColor,
                ),
                onTap: () => _voirPatientDetail(patient),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaysAppointments() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    const Text(
                      'Rendez-vous du jour',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: _voirTousRendezVous,
                  child: const Text('Voir tout'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ..._patientsAvecRendezVous.map((patient) {
              Color statusColor = _getAppointmentStatusColor(patient['statut']);
              
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue[50],
                    child: Text(
                      patient['nom'][0],
                      style: TextStyle(
                        color: Colors.blue[800],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(patient['nom']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${patient['age']} ans - ${patient['heure']}'),
                      Text(
                        patient['symptomes'],
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      _getAppointmentStatusText(patient['statut']),
                      style: TextStyle(
                        fontSize: 12,
                        color: statusColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  onTap: () => _voirPatientDetail(patient),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Actions rapides',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildActionButton(
                  icon: Icons.add,
                  label: 'Nouveau patient',
                  color: Colors.green,
                  onPressed: _ajouterPatient,
                ),
                _buildActionButton(
                  icon: Icons.description,
                  label: 'Émettre ordonnance',
                  color: Colors.purple,
                  onPressed: _emettreOrdonnance,
                ),
                _buildActionButton(
                  icon: Icons.medical_services,
                  label: 'Prescrire examens',
                  color: Colors.orange,
                  onPressed: _prescrireExamens,
                ),
                _buildActionButton(
                  icon: Icons.history,
                  label: 'Voir antécédents',
                  color: Colors.blue,
                  onPressed: _voirAntecedents,
                ),
                _buildActionButton(
                  icon: Icons.chat,
                  label: 'Messagerie',
                  color: Colors.teal,
                  onPressed: _ouvrirMessagerie,
                ),
                _buildActionButton(
                  icon: Icons.download,
                  label: 'Exporter données',
                  color: Colors.indigo,
                  onPressed: _exporterDonnees,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 110,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.1),
          foregroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientsPage() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SearchBar(
            hintText: 'Rechercher un patient...',
            leading: const Icon(Icons.search),
            onChanged: (value) {
              // Implémenter la recherche
            },
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _patientsAvecRendezVous.length,
            itemBuilder: (context, index) {
              final patient = _patientsAvecRendezVous[index];
              return _buildPatientCard(patient);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPatientCard(Map<String, dynamic> patient) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue[50],
          child: Text(
            patient['nom'][0],
            style: TextStyle(
              color: Colors.blue[800],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(patient['nom']),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${patient['age']} ans'),
            Text(
              patient['symptomes'],
              style: const TextStyle(fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'details',
              child: ListTile(
                leading: Icon(Icons.info),
                title: Text('Détails'),
              ),
            ),
            const PopupMenuItem(
              value: 'ordonnance',
              child: ListTile(
                leading: Icon(Icons.description),
                title: Text('Émettre ordonnance'),
              ),
            ),
            const PopupMenuItem(
              value: 'historique',
              child: ListTile(
                leading: Icon(Icons.history),
                title: Text('Historique médical'),
              ),
            ),
            const PopupMenuItem(
              value: 'rdv',
              child: ListTile(
                leading: Icon(Icons.calendar_today),
                title: Text('Planifier RDV'),
              ),
            ),
          ],
          onSelected: (value) {
            switch (value) {
              case 'details':
                _voirPatientDetail(patient);
                break;
              case 'ordonnance':
                _emettreOrdonnancePourPatient(patient);
                break;
              case 'historique':
                _voirHistoriquePatient(patient);
                break;
              case 'rdv':
                _planifierRdvPatient(patient);
                break;
            }
          },
        ),
        onTap: () => _voirPatientDetail(patient),
      ),
    );
  }

  Widget _buildCalendarPage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.calendar_today, size: 100, color: Colors.grey),
          const SizedBox(height: 20),
          const Text(
            'Calendrier des consultations',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'Fonctionnalité à implémenter\navec un calendrier interactif',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _voirAgendaComplet,
            child: const Text('Voir agenda complet'),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdonnancesPage() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: SearchBar(
                  hintText: 'Rechercher une ordonnance...',
                  leading: const Icon(Icons.search),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: _filtrerOrdonnances,
              ),
            ],
          ),
        ),
        Expanded(
          child: _ordonnances.isEmpty
              ? _buildEmptyOrdonnances()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _ordonnances.length,
                  itemBuilder: (context, index) {
                    return _buildOrdonnanceCard(_ordonnances[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildOrdonnanceCard(Map<String, dynamic> ordonnance) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.purple[50],
          child: const Icon(Icons.description, color: Colors.purple),
        ),
        title: Text(ordonnance['patient']),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateFormat('dd/MM/yyyy').format(ordonnance['date'])),
            Text(
              ordonnance['medicaments'].join(', '),
              style: const TextStyle(fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: Chip(
          label: Text(
            ordonnance['statut'].toUpperCase(),
            style: const TextStyle(fontSize: 10, color: Colors.white),
          ),
          backgroundColor: ordonnance['statut'] == 'émise'
              ? Colors.orange
              : ordonnance['statut'] == 'validée'
                  ? Colors.green
                  : Colors.grey,
        ),
        onTap: () => _voirOrdonnanceDetail(ordonnance),
      ),
    );
  }

  Widget _buildEmptyOrdonnances() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.description, size: 100, color: Colors.grey),
          const SizedBox(height: 20),
          const Text(
            'Aucune ordonnance',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'Émettez votre première ordonnance\npour un patient',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _emettreOrdonnance,
            child: const Text('Émettre une ordonnance'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsPage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.bar_chart, size: 100, color: Colors.grey),
          const SizedBox(height: 20),
          const Text(
            'Statistiques médicales',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'Analyses et rapports à implémenter',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 30),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildStatBox('Patients/mois', '24', Colors.blue),
              _buildStatBox('Consultations', '156', Colors.green),
              _buildStatBox('Ordonnances', '89', Colors.purple),
              _buildStatBox('Taux de remplissage', '92%', Colors.orange),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String title, String value, Color color) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // Méthodes utilitaires
  Color _getAppointmentStatusColor(String status) {
    switch (status) {
      case 'en_attente':
        return Colors.orange;
      case 'en_cours':
        return Colors.blue;
      case 'confirme':
        return Colors.green;
      case 'annule':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getAppointmentStatusText(String status) {
    switch (status) {
      case 'en_attente':
        return 'En attente';
      case 'en_cours':
        return 'En cours';
      case 'confirme':
        return 'Confirmé';
      case 'annule':
        return 'Annulé';
      default:
        return 'Inconnu';
    }
  }

  // Actions
  void _voirPatientDetail(Map<String, dynamic> patient) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return _buildPatientDetailSheet(patient);
      },
    );
  }

  Widget _buildPatientDetailSheet(Map<String, dynamic> patient) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient['nom'],
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('${patient['age']} ans'),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 20),
          
          // Symptômes
          const Text(
            'Symptômes actuels:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(patient['symptomes']),
          const SizedBox(height: 20),
          
          // Antécédents
          const Text(
            'Antécédents médicaux:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: (patient['antecedents'] as List? ?? [])
                .map((antecedent) => Chip(
                      label: Text(antecedent),
                      backgroundColor: Colors.red[50],
                    ))
                .toList(),
          ),
          const Spacer(),
          
          // Actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _emettreOrdonnancePourPatient(patient),
                  icon: const Icon(Icons.description),
                  label: const Text('Émettre ordonnance'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _planifierRdvPatient(patient),
                  icon: const Icon(Icons.calendar_today),
                  label: const Text('Planifier RDV'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _emettreOrdonnance() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Nouvelle ordonnance')),
          body: const Center(child: Text('Formulaire d\'ordonnance à implémenter')),
        ),
      ),
    );
  }

  void _emettreOrdonnancePourPatient(Map<String, dynamic> patient) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text('Ordonnance pour ${patient['nom']}'),
          ),
          body: const Center(child: Text('Formulaire d\'ordonnance pré-rempli')),
        ),
      ),
    );
  }

  // Autres actions à implémenter
  void _showNotifications() {}
  void _showSettings() {}
  void _ajouterRendezVous() {}
  void _voirTousRendezVous() {}
  void _ajouterPatient() {}
  void _prescrireExamens() {}
  void _voirAntecedents() {}
  void _ouvrirMessagerie() {}
  void _exporterDonnees() {}
  void _voirOrdonnanceDetail(Map<String, dynamic> ordonnance) {}
  void _filtrerOrdonnances() {}
  void _voirAgendaComplet() {}
  void _voirHistoriquePatient(Map<String, dynamic> patient) {}
  void _planifierRdvPatient(Map<String, dynamic> patient) {}
}
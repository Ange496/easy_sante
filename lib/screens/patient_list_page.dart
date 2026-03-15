import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/utilisateur.dart';
import 'symptome_page.dart';
import 'antecedent_page.dart';
import 'rendezvous_page.dart';
import 'ordonnance_page.dart';

class PatientListPage extends StatefulWidget {
  final Map medecin;
  const PatientListPage(this.medecin, {super.key});

  @override
  State<PatientListPage> createState() => _PatientListPageState();
}

class _PatientListPageState extends State<PatientListPage> {
  List<Utilisateur> _patients = [];

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    final db = await DBHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'utilisateur',
      where: 'role = ?',
      whereArgs: ['patient'],
    );

    setState(() {
      _patients = maps.map((e) => Utilisateur.fromMap(e)).toList();
    });
  }

  void _openPatientDetails(Utilisateur patient) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SizedBox(
          height: 280,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.sick),
                title: const Text("Symptômes"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          SymptomePage(idPatient: patient.id!),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text("Antécédents"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AntecedentPage(idPatient: patient.id!),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text("Rendez-vous"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          RendezVousPage(idPatient: patient.id!),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.receipt),
                title: const Text("Ordonnances"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          OrdonnancePage(idPatient: patient.id!),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Liste des Patients")),
      body: _patients.isEmpty
          ? const Center(child: Text("Aucun patient enregistré"))
          : ListView.builder(
              itemCount: _patients.length,
              itemBuilder: (_, index) {
                final p = _patients[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(p.nom),
                    subtitle: Text(p.email),
                    trailing: const Icon(Icons.arrow_forward),
                    onTap: () => _openPatientDetails(p),
                  ),
                );
              },
            ),
    );
  }
}

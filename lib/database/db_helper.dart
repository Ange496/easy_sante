import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';



class DBHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    // On desktop platforms, initialize sqflite ffi.
    // Wrap Platform checks to avoid UnsupportedOperation on some runtimes.
    try {
      if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
        debugPrint('DBHelper: sqflite ffi initialized for desktop');
      }
    } catch (e) {
      debugPrint('DBHelper: platform check/init skipped: $e');
    }

    final path = join(await getDatabasesPath(), 'easysante.db');
    try {
      debugPrint('DBHelper: opening database at $path');
      try {
        debugPrint('DBHelper: databaseFactory type = ${databaseFactory.runtimeType}');
      } catch (e) {
        debugPrint('DBHelper: cannot read databaseFactory type: $e');
      }
      final db = await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
      );
      debugPrint('DBHelper: database opened successfully');
      return db;
    } catch (e, s) {
      debugPrint('DBHelper: failed to open database: $e');
      debugPrint('$s');
      rethrow;
    }
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE utilisateur(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT,
        email TEXT UNIQUE,
        mot_de_passe TEXT,
        role TEXT
      )
    ''');

  await db.execute('''
  CREATE TABLE symptomes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    patient_id INTEGER NOT NULL,
    description TEXT NOT NULL,
    intensite TEXT NOT NULL,
    localisation TEXT,
    date_debut DATETIME NOT NULL,
    duree TEXT,
    notes TEXT,
    statut TEXT DEFAULT 'en_attente',
    envoye_au_medecin INTEGER DEFAULT 0,
    medecin_id INTEGER,
    date_creation DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES users (id),
    FOREIGN KEY (medecin_id) REFERENCES medecins (id)
  )
''');


    await db.execute('''
  CREATE TABLE antecedents (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    patient_id INTEGER NOT NULL,
    type TEXT NOT NULL,
    description TEXT NOT NULL,
    criticite TEXT,
    date DATETIME,
    medicaments TEXT,
    medecin_traitant TEXT,
    notes TEXT,
    statut TEXT DEFAULT 'en_attente',
    envoye_au_medecin INTEGER DEFAULT 0,
    medecin_id INTEGER,
    date_creation DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES users (id),
    FOREIGN KEY (medecin_id) REFERENCES medecins (id)
  )
''');

    await db.execute('''
      CREATE TABLE rendezvous(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_patient INTEGER,
        id_medecin INTEGER,
        specialite TEXT,
        date TEXT,
        heure TEXT,
        statut TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE ordonnance(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_patient INTEGER,
        id_medecin INTEGER,
        nom_medicament TEXT,
        posologie TEXT,
        date_prescription TEXT
      )
    ''');

    await db.execute('''
  CREATE TABLE notifications (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    patient_id INTEGER,
    medecin_id INTEGER,
    type TEXT NOT NULL, -- 'symptome', 'rdv', 'message'
    titre TEXT NOT NULL,
    message TEXT NOT NULL,
    lu INTEGER DEFAULT 0,
    date_creation DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES users (id),
    FOREIGN KEY (medecin_id) REFERENCES medecins (id)
  )
''');
  }
}

import '../database/db_helper.dart';
import 'package:sqflite/sqflite.dart';

class AuthService {

  static Future<bool> register(
      String nom, String email, String password, String role) async {
    final db = await DBHelper.database;
    try {
      await db.insert('utilisateur', {
        'nom': nom,
        'email': email,
        'mot_de_passe': password,
        'role': role,
      });
      return true;
    } on DatabaseException catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('unique') || msg.contains('constraint')) {
        // Email déjà utilisé
        return false;
      }
      rethrow;
    }
  }

  static Future<Map<String, dynamic>?> login(
      String email, String password) async {
    final db = await DBHelper.database;
    final res = await db.query(
      'utilisateur',
      where: 'email=? AND mot_de_passe=?',
      whereArgs: [email, password],
    );
    return res.isNotEmpty ? res.first : null;
  }
}

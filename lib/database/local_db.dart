import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabase {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'resume_builder.db');

    // TEMP: Delete existing db for testing schema changes (REMOVE LATER)
    // await deleteDatabase(path);

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Personal details table
        await db.execute('''
          CREATE TABLE personal_details (
            id INTEGER PRIMARY KEY,
            name TEXT,
            email TEXT,
            contact_no TEXT,
            image TEXT,
            address TEXT,
            linkedin_id TEXT
          )
        ''');

        // Education details table
        await db.execute('''
          CREATE TABLE education_details (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            degree TEXT,
            institute TEXT,
            year TEXT
          )
        ''');

        // Skills table
        await db.execute('''
          CREATE TABLE skills (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            skill_name TEXT
          )
        ''');

        // Experience table
        await db.execute('''
          CREATE TABLE experience (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            name TEXT,
            duration TEXT,
            company_name TEXT,
            description TEXT
          )
        ''');

        // Objectives table
        await db.execute('''
          CREATE TABLE objectives (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            description TEXT
          )
        ''');

        // Add versioning to track edits
        await db.execute('''
          CREATE TABLE user_pdfs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            file_path TEXT,
            original_name TEXT,
            version INTEGER DEFAULT 1,
            parent_version_id INTEGER,
            modified_at TEXT
          )
        ''');
      },
    );
  }

  // Save or update user personal details
  static Future<void> savePersonalDetails(Map<String, dynamic> data) async {
    final db = await database;

    // Check if data already exists for this user
    final existing = await db.query(
      'personal_details',
      where: 'id = ?',
      whereArgs: [data['id']],
    );

    try {
      if (existing.isNotEmpty) {
        // Update existing data
        await db.update(
          'personal_details',
          data,
          where: 'id = ?',
          whereArgs: [data['id']],
        );
      } else {
        // Insert new data
        await db.insert('personal_details', data);
      }
    } catch (e) {
      print("Error saving personal details: $e");
    }
  }

  // Fetch personal details for a specific user
  static Future<Map<String, dynamic>?> getPersonalDetails(int userId) async {
    final db = await database;
    try {
      final result = await db.query(
        'personal_details',
        where: 'id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      print("Error fetching personal details: $e");
      return null;
    }
  }

  // Clear personal details for a user
  static Future<void> clearPersonalDetails(int userId) async {
    final db = await database;
    try {
      await db.delete('personal_details', where: 'id = ?', whereArgs: [userId]);
    } catch (e) {
      print("Error clearing personal details: $e");
    }
  }

  // Save entire user data to SharedPreferences
  static Future<void> saveUser(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(userData));
  }

  // Get user details from SharedPreferences
  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    String? userJson = prefs.getString('user');
    return userJson != null ? jsonDecode(userJson) : null;
  }

  // Update user data in SharedPreferences
  static Future<void> updateUser(Map<String, dynamic> newUserData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(newUserData));
  }

  // Clear user data (logout)
  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
  }

  // EDUCATION DETAILS methods

  static Future<void> insertEducationDetail(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('education_details', data);
  }

  static Future<void> deleteEducationDetails(int userId) async {
    final db = await database;
    await db.delete(
      'education_details',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  static Future<List<Map<String, dynamic>>> getEducationDetails(
      int userId) async {
    final db = await database;
    return await db.query(
      'education_details',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  static Future<void> deleteSingleEducationDetail(
      int userId, String degree) async {
    final db = await database;
    await db.delete(
      'education_details',
      where: 'user_id = ? AND degree = ?',
      whereArgs: [userId, degree],
    );
  }

  // Skills methods
  static Future<void> insertSkill(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('skills', data);
  }

  static Future<List<Map<String, dynamic>>> getSkills(int userId) async {
    final db = await database;
    return await db.query('skills', where: 'user_id = ?', whereArgs: [userId]);
  }

  static Future<void> deleteSkill(int userId, int skillId) async {
    final db = await database;
    await db.delete(
      'skills',
      where: 'user_id = ? AND id = ?',
      whereArgs: [userId, skillId],
    );
  }

  // Experience methods
  static Future<void> insertExperience(Map<String, dynamic> experience) async {
    final db = await database;
    await db.insert(
      'experience',
      experience,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getExperience(int userId) async {
    final db = await database;
    return await db.query(
      'experience',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  static Future<void> deleteExperience(int userId, int experienceId) async {
    final db = await database;
    await db.delete(
      'experience',
      where: 'user_id = ? AND id = ?',
      whereArgs: [userId, experienceId],
    );
  }

  // Objectives methods
  static Future<void> insertObjective(Map<String, dynamic> objective) async {
    final db = await database;
    await db.insert(
      'objectives',
      objective,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getObjectives(int userId) async {
    final db = await database;
    return await db.query(
      'objectives',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  static Future<void> deleteObjective(int userId, int objectiveId) async {
    final db = await database;
    await db.delete(
      'objectives',
      where: 'user_id = ? AND id = ?',
      whereArgs: [userId, objectiveId],
    );
  }

  // In LocalDatabase class
  static Future<int> savePdfRecord({
    required int userId,
    required String filePath,
    required String originalName,
  }) async {
    final db = await database;
    return await db.insert('user_pdfs', {
      'user_id': userId,
      'file_path': filePath,
      'original_name': originalName,
      'modified_at': DateTime.now().toString(),
    });
  }

  static Future<List<Map<String, dynamic>>> getUserPdfs(int userId) async {
    final db = await database;
    return await db.query(
      'user_pdfs',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'modified_at DESC',
    );
  }

  static Future<void> deletePdfRecord(int fileId) async {
    final db = await database;
    await db.delete(
      'user_pdfs',
      where: 'id = ?',
      whereArgs: [fileId],
    );
  }
}

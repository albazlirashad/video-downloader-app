import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/download_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('video_downloader.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE downloads (
        id TEXT PRIMARY KEY,
        url TEXT NOT NULL,
        title TEXT NOT NULL,
        thumbnail TEXT,
        duration INTEGER NOT NULL,
        platform TEXT NOT NULL,
        type INTEGER NOT NULL,
        status INTEGER NOT NULL,
        quality TEXT NOT NULL,
        progress REAL NOT NULL,
        downloadedBytes INTEGER NOT NULL,
        totalBytes INTEGER NOT NULL,
        filePath TEXT,
        createdAt TEXT NOT NULL,
        completedAt TEXT,
        errorMessage TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertDownload(DownloadItem download) async {
    final db = await database;
    return await db.insert(
      'downloads',
      download.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateDownload(DownloadItem download) async {
    final db = await database;
    return await db.update(
      'downloads',
      download.toMap(),
      where: 'id = ?',
      whereArgs: [download.id],
    );
  }

  Future<int> deleteDownload(String id) async {
    final db = await database;
    return await db.delete(
      'downloads',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<DownloadItem>> getAllDownloads() async {
    final db = await database;
    final result = await db.query(
      'downloads',
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => DownloadItem.fromMap(map)).toList();
  }

  Future<List<DownloadItem>> getDownloadsByStatus(DownloadStatus status) async {
    final db = await database;
    final result = await db.query(
      'downloads',
      where: 'status = ?',
      whereArgs: [status.index],
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => DownloadItem.fromMap(map)).toList();
  }

  Future<DownloadItem?> getDownloadById(String id) async {
    final db = await database;
    final result = await db.query(
      'downloads',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return DownloadItem.fromMap(result.first);
  }

  Future<int> clearHistory() async {
    final db = await database;
    return await db.delete('downloads');
  }

  Future<int> clearCompletedDownloads() async {
    final db = await database;
    return await db.delete(
      'downloads',
      where: 'status = ?',
      whereArgs: [DownloadStatus.completed.index],
    );
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final result = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (result.isEmpty) return null;
    return result.first['value'] as String;
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}

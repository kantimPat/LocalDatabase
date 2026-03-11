import 'package:flutter_localdb/model/note_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notes.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        deadline TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE tags (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        color INTEGER NOT NULL
      )
    ''');

    // ลบ FOREIGN KEY และ composite PRIMARY KEY ออก เพราะ Web SQLite ไม่รองรับ
    await db.execute('''
      CREATE TABLE note_tags (
        note_id INTEGER NOT NULL,
        tag_id INTEGER NOT NULL
      )
    ''');
  }

  // ─── Notes ───────────────────────────────────────────────────────

  Future<int> insertNote(Note note) async {
    final db = await database;
    final map = note.toMap()..remove('id');
    final id = await db.insert('notes', map);
    for (final tag in note.tags) {
      if (tag.id != null) {
        // ตรวจว่ายังไม่มี record นี้ก่อน insert
        final existing = await db.query(
          'note_tags',
          where: 'note_id = ? AND tag_id = ?',
          whereArgs: [id, tag.id],
        );
        if (existing.isEmpty) {
          await db.insert('note_tags', {'note_id': id, 'tag_id': tag.id});
        }
      }
    }
    return id;
  }

  Future<List<Note>> getAllNotes({int? tagId}) async {
    final db = await database;
    List<Map<String, dynamic>> maps;

    if (tagId != null) {
      maps = await db.rawQuery('''
        SELECT DISTINCT notes.* FROM notes
        INNER JOIN note_tags ON notes.id = note_tags.note_id
        WHERE note_tags.tag_id = ?
        ORDER BY notes.createdAt DESC
      ''', [tagId]);
    } else {
      maps = await db.query('notes', orderBy: 'createdAt DESC');
    }

    final notes = maps.map((map) => Note.fromMap(map)).toList();
    for (int i = 0; i < notes.length; i++) {
      notes[i] = notes[i].copyWith(tags: await getTagsForNote(notes[i].id!));
    }
    return notes;
  }

  Future<Note?> getNoteById(int id) async {
    final db = await database;
    final maps = await db.query('notes', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      final note = Note.fromMap(maps.first);
      return note.copyWith(tags: await getTagsForNote(id));
    }
    return null;
  }

  Future<int> updateNote(Note note) async {
    final db = await database;
    await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
    await db.delete('note_tags', where: 'note_id = ?', whereArgs: [note.id]);
    for (final tag in note.tags) {
      if (tag.id != null) {
        await db.insert('note_tags', {'note_id': note.id, 'tag_id': tag.id});
      }
    }
    return note.id!;
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    await db.delete('note_tags', where: 'note_id = ?', whereArgs: [id]);
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  // ─── Tags ─────────────────────────────────────────────────────────

  Future<int> insertTag(Tag tag) async {
    final db = await database;
    // ตรวจสอบว่ามีชื่อนี้อยู่แล้วหรือเปล่า
    final existing = await db.query(
      'tags',
      where: 'name = ?',
      whereArgs: [tag.name],
    );
    if (existing.isNotEmpty) {
      return existing.first['id'] as int;
    }
    return await db.insert('tags', tag.toMap()..remove('id'));
  }

  Future<List<Tag>> getAllTags() async {
    final db = await database;
    final maps = await db.query('tags', orderBy: 'name ASC');
    return maps.map((map) => Tag.fromMap(map)).toList();
  }

  Future<List<Tag>> getTagsForNote(int noteId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT tags.* FROM tags
      INNER JOIN note_tags ON tags.id = note_tags.tag_id
      WHERE note_tags.note_id = ?
    ''', [noteId]);
    return maps.map((map) => Tag.fromMap(map)).toList();
  }

  Future<int> deleteTag(int id) async {
    final db = await database;
    await db.delete('note_tags', where: 'tag_id = ?', whereArgs: [id]);
    return await db.delete('tags', where: 'id = ?', whereArgs: [id]);
  }
}
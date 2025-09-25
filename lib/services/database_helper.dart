import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/tarjeta.dart';
import '../models/gasto.dart';
import '../models/deuda.dart';
import '../models/recordatorio.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'finanzas_v3.db');

    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabla de tarjetas
    await db.execute('''
      CREATE TABLE tarjetas (
        id TEXT PRIMARY KEY,
        nombre TEXT NOT NULL,
        banco TEXT NOT NULL,
        tipo TEXT NOT NULL,
        limiteCredito REAL NOT NULL,
        diaCorte INTEGER NOT NULL,
        diaPago INTEGER NOT NULL,
        color TEXT NOT NULL,
        saldoActual REAL NOT NULL DEFAULT 0.0
      )
    ''');

    // Tabla de gastos
    await db.execute('''
      CREATE TABLE gastos (
        id TEXT PRIMARY KEY,
        descripcion TEXT NOT NULL,
        monto REAL NOT NULL,
        categoria TEXT NOT NULL,
        tarjetaId TEXT NOT NULL,
        fecha TEXT NOT NULL,
        esPagoEnCuotas INTEGER NOT NULL DEFAULT 0,
        cuotaActual INTEGER,
        numeroCuotas INTEGER,
        FOREIGN KEY (tarjetaId) REFERENCES tarjetas (id) ON DELETE CASCADE
      )
    ''');

    // Tabla de deudas
    await db.execute('''
      CREATE TABLE deudas (
        id TEXT PRIMARY KEY,
        nombre TEXT NOT NULL,
        tipo INTEGER NOT NULL,
        montoOriginal REAL NOT NULL,
        montoActual REAL NOT NULL,
        tasaInteresMensual REAL,
        pagoMinimo REAL,
        fechaCreacion TEXT NOT NULL DEFAULT (datetime('now')),
        fechaVencimiento TEXT,
        entidad TEXT,
        notas TEXT,
        historialPagos TEXT DEFAULT '[]'
      )
    ''');

    // Tabla de recordatorios
    await db.execute('''
      CREATE TABLE recordatorios (
        id TEXT PRIMARY KEY,
        titulo TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        tipo TEXT NOT NULL,
        prioridad TEXT NOT NULL,
        fechaVencimiento TEXT NOT NULL,
        esRecurrente INTEGER NOT NULL DEFAULT 0,
        completado INTEGER NOT NULL DEFAULT 0,
        tarjetaId TEXT,
        FOREIGN KEY (tarjetaId) REFERENCES tarjetas (id) ON DELETE SET NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Recrear tabla deudas con la nueva estructura
      await db.execute('DROP TABLE IF EXISTS deudas');
      await db.execute('''
        CREATE TABLE deudas (
          id TEXT PRIMARY KEY,
          nombre TEXT NOT NULL,
          tipo INTEGER NOT NULL,
          montoOriginal REAL NOT NULL,
          montoActual REAL NOT NULL,
          tasaInteresMensual REAL,
          pagoMinimo REAL,
          fechaCreacion TEXT NOT NULL DEFAULT (datetime('now')),
          fechaVencimiento TEXT,
          entidad TEXT,
          notas TEXT,
          historialPagos TEXT
        )
      ''');
    }
    if (oldVersion < 3) {
      // Asegurar que la tabla deudas tenga la estructura correcta
      await db.execute('DROP TABLE IF EXISTS deudas');
      await db.execute('''
        CREATE TABLE deudas (
          id TEXT PRIMARY KEY,
          nombre TEXT NOT NULL,
          tipo INTEGER NOT NULL,
          montoOriginal REAL NOT NULL,
          montoActual REAL NOT NULL,
          tasaInteresMensual REAL,
          pagoMinimo REAL,
          fechaCreacion TEXT NOT NULL DEFAULT (datetime('now')),
          fechaVencimiento TEXT,
          entidad TEXT,
          notas TEXT,
          historialPagos TEXT DEFAULT '[]'
        )
      ''');
    }
  }

  // ===== OPERACIONES TARJETAS =====
  Future<int> insertarTarjeta(Tarjeta tarjeta) async {
    final db = await database;
    try {
      await db.insert('tarjetas', tarjeta.toMap());
      return 1;
    } catch (e) {
      // Si ya existe, usar REPLACE para actualizar
      await db.insert(
        'tarjetas',
        tarjeta.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return 1;
    }
  }

  Future<List<Tarjeta>> obtenerTarjetas() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tarjetas');
    return List.generate(maps.length, (i) => Tarjeta.fromMap(maps[i]));
  }

  Future<int> actualizarTarjeta(Tarjeta tarjeta) async {
    final db = await database;
    return await db.update(
      'tarjetas',
      tarjeta.toMap(),
      where: 'id = ?',
      whereArgs: [tarjeta.id],
    );
  }

  Future<int> eliminarTarjeta(String id) async {
    final db = await database;
    return await db.delete('tarjetas', where: 'id = ?', whereArgs: [id]);
  }

  // ===== OPERACIONES GASTOS =====
  Future<int> insertarGasto(Gasto gasto) async {
    final db = await database;
    try {
      await db.insert('gastos', gasto.toMap());
      return 1;
    } catch (e) {
      // Si ya existe, usar REPLACE para actualizar
      await db.insert(
        'gastos',
        gasto.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return 1;
    }
  }

  Future<List<Gasto>> obtenerGastos() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'gastos',
      orderBy: 'fecha DESC',
    );
    return List.generate(maps.length, (i) => Gasto.fromMap(maps[i]));
  }

  Future<int> actualizarGasto(Gasto gasto) async {
    final db = await database;
    return await db.update(
      'gastos',
      gasto.toMap(),
      where: 'id = ?',
      whereArgs: [gasto.id],
    );
  }

  Future<int> eliminarGasto(String id) async {
    final db = await database;
    return await db.delete('gastos', where: 'id = ?', whereArgs: [id]);
  }

  // ===== OPERACIONES DEUDAS =====
  Future<int> insertarDeuda(Deuda deuda) async {
    final db = await database;
    try {
      await db.insert('deudas', deuda.toMap());
      return 1;
    } catch (e) {
      // Si ya existe, usar REPLACE para actualizar
      await db.insert(
        'deudas',
        deuda.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return 1;
    }
  }

  Future<List<Deuda>> obtenerDeudas() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'deudas',
      orderBy: 'fechaCreacion DESC',
    );
    return List.generate(maps.length, (i) => Deuda.fromMap(maps[i]));
  }

  Future<int> actualizarDeuda(Deuda deuda) async {
    final db = await database;
    return await db.update(
      'deudas',
      deuda.toMap(),
      where: 'id = ?',
      whereArgs: [deuda.id],
    );
  }

  Future<int> eliminarDeuda(String id) async {
    final db = await database;
    return await db.delete('deudas', where: 'id = ?', whereArgs: [id]);
  }

  // ===== OPERACIONES RECORDATORIOS =====
  Future<int> insertarRecordatorio(Recordatorio recordatorio) async {
    final db = await database;
    try {
      await db.insert('recordatorios', recordatorio.toMap());
      return 1;
    } catch (e) {
      // Si ya existe, usar REPLACE para actualizar
      await db.insert(
        'recordatorios',
        recordatorio.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return 1;
    }
  }

  Future<List<Recordatorio>> obtenerRecordatorios() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recordatorios',
      orderBy: 'fechaVencimiento ASC',
    );
    return List.generate(maps.length, (i) => Recordatorio.fromMap(maps[i]));
  }

  Future<int> actualizarRecordatorio(Recordatorio recordatorio) async {
    final db = await database;
    return await db.update(
      'recordatorios',
      recordatorio.toMap(),
      where: 'id = ?',
      whereArgs: [recordatorio.id],
    );
  }

  Future<int> eliminarRecordatorio(String id) async {
    final db = await database;
    return await db.delete('recordatorios', where: 'id = ?', whereArgs: [id]);
  }

  // ===== UTILIDADES =====
  Future<void> cerrarDatabase() async {
    final db = await database;
    db.close();
  }

  Future<void> eliminarTodosLosDatos() async {
    final db = await database;
    await db.delete('recordatorios');
    await db.delete('deudas');
    await db.delete('gastos');
    await db.delete('tarjetas');
  }
}

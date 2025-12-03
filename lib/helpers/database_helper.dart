// lib/helpers/database_helper.dart
import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/product.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _db;
  final List<Product> _sample = [
    Product(
      title: 'Camiseta',
      description: 'Camiseta algodón',
      price: 12.99,
      image: 'assets/images/camiseta.png',
      stock: 10,
    ),
    Product(
      title: 'Taza',
      description: 'Taza cerámica',
      price: 6.50,
      image: 'assets/images/taza.png',
      stock: 20,
    ),
    Product(
      title: 'Gorra',
      description: 'Gorra deportiva',
      price: 9.75,
      image: 'assets/images/gorra.png',
      stock: 15,
    ),
  ];

  Future<Database> get database async {
    if (kIsWeb) {
      throw Exception('No DB on web — use getProducts() fallback.');
    }
    if (_db != null) return _db!;
    return _db = await _initDb();
  }

  Future<Database> _initDb() async {
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'marketmini.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        description TEXT,
        price REAL,
        image TEXT,
        stock INTEGER
      );
    ''');

    for (var p in _sample) {
      await db.insert('products', p.toMap());
    }
  }

  Future<List<Product>> getProducts() async {
    try {
      if (kIsWeb) {
        return _sample
            .map(
              (p) => Product(
                id: null,
                title: p.title,
                description: p.description,
                price: p.price,
                image: p.image,
                stock: p.stock,
              ),
            )
            .toList();
      }

      final db = await database;
      final res = await db.query('products', orderBy: 'id DESC');
      if (res.isEmpty) {
        return _sample
            .map(
              (p) => Product(
                id: null,
                title: p.title,
                description: p.description,
                price: p.price,
                image: p.image,
                stock: p.stock,
              ),
            )
            .toList();
      }
      return res.map((e) => Product.fromMap(e)).toList();
    } catch (e) {
      return _sample
          .map(
            (p) => Product(
              id: null,
              title: p.title,
              description: p.description,
              price: p.price,
              image: p.image,
              stock: p.stock,
            ),
          )
          .toList();
    }
  }

  Future<int> insertProduct(Product p) async {
    if (kIsWeb) throw Exception('Insert not supported on web in this demo.');
    final db = await database;
    return await db.insert('products', p.toMap());
  }
}

import 'package:sqflite/sqflite.dart';
import '../models/transaction_model.dart';
import '../database/database_helper.dart';

class TransactionService {
  // Mengambil instance DatabaseHelper yang sudah ada
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // 1. Tambah Transaksi Baru
  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await _dbHelper.database;
    return await db.insert(
      'transactions',
      transaction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // 2. Ambil Semua Data Transaksi (diurutkan dari tanggal terbaru)
  Future<List<TransactionModel>> getTransactions() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
    );

    return List.generate(maps.length, (i) {
      return TransactionModel.fromMap(maps[i]);
    });
  }

  // 3. Perbarui Transaksi
  Future<int> updateTransaction(TransactionModel transaction) async {
    final db = await _dbHelper.database;
    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  // 4. Hapus Transaksi Berdasarkan ID
  Future<int> deleteTransaction(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 5. Hitung Total Pemasukan
  Future<double> getTotalIncome() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'Pemasukan'",
    );
    if (result.isNotEmpty && result.first['total'] != null) {
      return (result.first['total'] as num).toDouble();
    }
    return 0.0;
  }

  // 6. Hitung Total Pengeluaran
  Future<double> getTotalExpense() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE type = 'Pengeluaran'",
    );
    if (result.isNotEmpty && result.first['total'] != null) {
      return (result.first['total'] as num).toDouble();
    }
    return 0.0;
  }

  // 7. Hitung Saldo Akhir (Total Pemasukan - Total Pengeluaran)
  Future<double> getBalance() async {
    final income = await getTotalIncome();
    final expense = await getTotalExpense();
    return income - expense;
  }
}
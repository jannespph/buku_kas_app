import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../models/transaction_model.dart';
import '../widgets/transaction_card.dart';
import 'add_transaction_screen.dart';
import 'edit_transaction_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TransactionModel> transactions = [];
  List<TransactionModel> filteredTransactions = [];
  double totalIncome = 0;
  double totalExpense = 0;
  double balance = 0;
  bool isLoading = true;

  final TextEditingController searchController = TextEditingController();
  String selectedTypeFilter = 'Semua'; // 'Semua', 'Pemasukan', 'Pengeluaran'

  // Variabel filter terpisah untuk Bulan dan Tahun
  int? selectedMonthFilter; // 1 sampai 12
  int? selectedYearFilter;  // contoh: 2026

  // Variabel untuk Pagination (Pembagian Halaman)
  int currentPage = 1;
  final int itemsPerPage = 5; // Batasi 5 transaksi per halaman

  final currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    loadData();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
    });
    transactions = await DatabaseHelper.instance.getTransactions();
    totalIncome = await DatabaseHelper.instance.getTotalIncome();
    totalExpense = await DatabaseHelper.instance.getTotalExpense();
    balance = await DatabaseHelper.instance.getBalance();

    _filterTransactions();

    setState(() {
      isLoading = false;
    });
  }

  void _onSearchChanged() {
    currentPage = 1;
    _filterTransactions();
  }

  // Fungsi Filter Gabungan (Pencarian, Tipe, Bulan, & Tahun)
  void _filterTransactions() {
    final query = searchController.text.toLowerCase();

    setState(() {
      filteredTransactions = transactions.where((tx) {
        final titleLower = tx.title.toLowerCase();
        final categoryLower = tx.category.toLowerCase();

        // 1. Filter Pencarian Teks
        final matchesSearch = titleLower.contains(query) || categoryLower.contains(query);

        // 2. Filter Tipe (Semua / Pemasukan / Pengeluaran)
        bool matchesType = true;
        if (selectedTypeFilter == 'Pemasukan') {
          matchesType = tx.type == 'Pemasukan';
        } else if (selectedTypeFilter == 'Pengeluaran') {
          matchesType = tx.type == 'Pengeluaran';
        }

        // 3. Filter Berdasarkan Bulan dan/atau Tahun
        bool matchesMonthYear = true;

        if (selectedMonthFilter != null || selectedYearFilter != null) {
          DateTime? txDate = DateTime.tryParse(tx.date);

          if (txDate != null) {
            if (selectedMonthFilter != null && txDate.month != selectedMonthFilter) {
              matchesMonthYear = false;
            }
            if (selectedYearFilter != null && txDate.year != selectedYearFilter) {
              matchesMonthYear = false;
            }
          } else {
            if (selectedMonthFilter != null) {
              String paddedMonth = selectedMonthFilter.toString().padLeft(2, '0');
              bool matchMonthStr = tx.date.contains('-$paddedMonth-') || tx.date.contains('/$paddedMonth/');
              if (!matchMonthStr) matchesMonthYear = false;
            }
            if (selectedYearFilter != null) {
              if (!tx.date.contains(selectedYearFilter.toString())) {
                matchesMonthYear = false;
              }
            }
          }
        }

        return matchesSearch && matchesType && matchesMonthYear;
      }).toList();
    });
  }

  // Dialog Pilih Bulan
  void _showMonthPicker(BuildContext context) async {
    final months = [
      {'id': 1, 'name': 'Januari'},
      {'id': 2, 'name': 'Februari'},
      {'id': 3, 'name': 'Maret'},
      {'id': 4, 'name': 'April'},
      {'id': 5, 'name': 'Mei'},
      {'id': 6, 'name': 'Juni'},
      {'id': 7, 'name': 'Juli'},
      {'id': 8, 'name': 'Agustus'},
      {'id': 9, 'name': 'September'},
      {'id': 10, 'name': 'Oktober'},
      {'id': 11, 'name': 'November'},
      {'id': 12, 'name': 'Desember'},
    ];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pilih Bulan'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: months.length,
              itemBuilder: (context, index) {
                final month = months[index];
                return ListTile(
                  title: Text(month['name'] as String),
                  onTap: () {
                    setState(() {
                      selectedMonthFilter = month['id'] as int;
                      currentPage = 1;
                      _filterTransactions();
                    });
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  selectedMonthFilter = null;
                  currentPage = 1;
                  _filterTransactions();
                });
                Navigator.pop(context);
              },
              child: const Text('Reset Bulan', style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  // Dialog Pilih Tahun
  void _showYearPicker(BuildContext context) async {
    final years = [2024, 2025, 2026, 2027, 2028, 2029, 2030];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pilih Tahun'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: years.length,
              itemBuilder: (context, index) {
                final year = years[index];
                return ListTile(
                  title: Text(year.toString()),
                  onTap: () {
                    setState(() {
                      selectedYearFilter = year;
                      currentPage = 1;
                      _filterTransactions();
                    });
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  selectedYearFilter = null;
                  currentPage = 1;
                  _filterTransactions();
                });
                Navigator.pop(context);
              },
              child: const Text('Reset Tahun', style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteTransaction(int id) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Data'),
          content: const Text('Apakah Anda yakin ingin menghapus transaksi ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await DatabaseHelper.instance.deleteTransaction(id);
      await loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaksi berhasil dihapus'),
        ),
      );
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalPages = (filteredTransactions.isEmpty)
        ? 1
        : (filteredTransactions.length / itemsPerPage).ceil();

    if (currentPage > totalPages) {
      currentPage = totalPages > 0 ? totalPages : 1;
    }

    int startIndex = (currentPage - 1) * itemsPerPage;
    int endIndex = startIndex + itemsPerPage;
    if (endIndex > filteredTransactions.length) {
      endIndex = filteredTransactions.length;
    }

    List<TransactionModel> paginatedTransactions = filteredTransactions.isEmpty
        ? []
        : filteredTransactions.sublist(startIndex, endIndex);

    String monthName = '';
    if (selectedMonthFilter != null) {
      const monthNames = ['', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
      monthName = monthNames[selectedMonthFilter!];
    }

    return Scaffold(
      backgroundColor: Colors.white, // <-- Background putih bersih
      appBar: AppBar(
        backgroundColor: const Color(0xFF1976D2), // <-- Warna biru AppBar lebih cerah dan segar
        centerTitle: true,
        title: const Text(
          'Dashboard Keuangan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.red),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kartu Saldo Utama (Warna Biru Keabu-abuan / Steel Blue)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: const Color(0xFF416993),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Saldo',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currencyFormat.format(balance),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.arrow_downward,
                                      color: Colors.greenAccent, size: 16),
                                  SizedBox(width: 4),
                                  Text('Pemasukan',
                                      style: TextStyle(
                                          color: Colors.white70)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currencyFormat.format(totalIncome),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.arrow_upward,
                                      color: Colors.redAccent, size: 16),
                                  SizedBox(width: 4),
                                  Text('Pengeluaran',
                                      style: TextStyle(
                                          color: Colors.white70)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currencyFormat.format(totalExpense),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Kotak Pencarian
              TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: 'Cari transaksi...',
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF416993)),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      searchController.clear();
                      FocusScope.of(context).unfocus();
                    },
                  )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF416993), width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
              const SizedBox(height: 16),

              // Tombol Filter Tipe (Pengeluaran bernuansa Merah)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: selectedTypeFilter == 'Semua',
                    selectedColor: const Color(0xFFD0E1F9),
                    labelStyle: TextStyle(
                      color: selectedTypeFilter == 'Semua' ? const Color(0xFF1976D2) : Colors.black87,
                      fontWeight: selectedTypeFilter == 'Semua' ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (bool selected) {
                      setState(() {
                        selectedTypeFilter = 'Semua';
                        currentPage = 1;
                        _filterTransactions();
                      });
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Pemasukan'),
                    selected: selectedTypeFilter == 'Pemasukan',
                    selectedColor: Colors.green.shade100,
                    labelStyle: TextStyle(
                      color: selectedTypeFilter == 'Pemasukan' ? Colors.green.shade800 : Colors.black87,
                      fontWeight: selectedTypeFilter == 'Pemasukan' ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (bool selected) {
                      setState(() {
                        selectedTypeFilter = 'Pemasukan';
                        currentPage = 1;
                        _filterTransactions();
                      });
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Pengeluaran'),
                    selected: selectedTypeFilter == 'Pengeluaran',
                    selectedColor: Colors.red.shade100, // <-- Warna latar merah saat dipilih
                    labelStyle: TextStyle(
                      color: selectedTypeFilter == 'Pengeluaran' ? Colors.red.shade800 : Colors.black87, // <-- Warna teks merah tegas
                      fontWeight: selectedTypeFilter == 'Pengeluaran' ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (bool selected) {
                      setState(() {
                        selectedTypeFilter = 'Pengeluaran';
                        currentPage = 1;
                        _filterTransactions();
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Filter Terpisah: Bulan & Tahun
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showMonthPicker(context),
                      icon: const Icon(Icons.calendar_month, size: 18, color: Color(0xFF416993)),
                      label: Text(
                        selectedMonthFilter == null
                            ? 'Pilih Bulan'
                            : 'Bulan: $monthName',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF416993)),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF416993)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showYearPicker(context),
                      icon: const Icon(Icons.date_range, size: 18, color: Color(0xFF416993)),
                      label: Text(
                        selectedYearFilter == null
                            ? 'Pilih Tahun'
                            : 'Tahun: $selectedYearFilter',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF416993)),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF416993)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Judul Riwayat & Jumlah Data
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Riwayat Transaksi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Total: ${filteredTransactions.length} data',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Daftar Transaksi (Maksimal 5 per halaman)
              filteredTransactions.isEmpty
                  ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text(
                    'Tidak ada transaksi yang ditemukan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
                  : Column(
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: paginatedTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = paginatedTransactions[index];
                      return TransactionCard(
                        transaction: transaction,
                        currencyFormat: currencyFormat,
                        onEdit: () async {
                          bool? result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditTransactionScreen(
                                transaction: transaction,
                              ),
                            ),
                          );
                          if (result == true) {
                            loadData();
                          }
                        },
                        onDelete: () =>
                            deleteTransaction(transaction.id!),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Tombol Navigasi Halaman (Pagination Controls)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton.icon(
                        onPressed: currentPage > 1
                            ? () {
                          setState(() {
                            currentPage--;
                          });
                        }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1976D2),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.chevron_left),
                        label: const Text('Sebelumnya'),
                      ),
                      Text(
                        'Hal $currentPage dari $totalPages',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ElevatedButton.icon(
                        onPressed: currentPage < totalPages
                            ? () {
                          setState(() {
                            currentPage++;
                          });
                        }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1976D2),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.chevron_right),
                        label: const Text('Berikutnya'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        onPressed: () async {
          bool? result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddTransactionScreen(),
            ),
          );
          if (result == true) {
            loadData();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
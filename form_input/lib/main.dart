// =====================================================================
// APLIKASI AKADEMIK MAHASISWA
// Tema: Indigo · Material 3 · Clean & Professional
// File: main.dart
// =====================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/mata_kuliah.dart';
import 'models/mahasiswa.dart';
import 'services/database_helper.dart';

void main() => runApp(const MyApp());


// =====================================================================
// DESIGN TOKENS — Palet warna & style global
// =====================================================================
class AppTokens {
  // Warna utama (indigo palette)
  static const Color primary = Color(0xFF4F46E5);      // Indigo-600
  static const Color primaryDark = Color(0xFF3730A3);  // Indigo-800
  static const Color primarySoft = Color(0xFFE0E7FF);  // Indigo-100
  static const Color accent = Color(0xFF6366F1);       // Indigo-500

  // Netral
  static const Color bg = Color(0xFFF5F6FA);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE5E7EB);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color danger = Color(0xFFEF4444);

  // Radius
  static const double rSm = 10;
  static const double rMd = 16;
  static const double rLg = 20;
  static const double rXl = 24;
}

// =====================================================================
// APLIKASI UTAMA
// =====================================================================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Akademik Mahasiswa',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: const DashboardPage(),
    );
  }

  ThemeData _buildTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      primary: AppTokens.primary,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppTokens.bg,
      fontFamily: 'Roboto',

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: AppTokens.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        foregroundColor: AppTokens.textPrimary,
        titleTextStyle: TextStyle(
          color: AppTokens.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),

      // Input
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: const TextStyle(color: AppTokens.textSecondary, fontSize: 14),
        labelStyle: const TextStyle(color: AppTokens.textSecondary),
        floatingLabelStyle: const TextStyle(
          color: AppTokens.primary,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: AppTokens.textSecondary,
        border: _border(AppTokens.border),
        enabledBorder: _border(AppTokens.border),
        focusedBorder: _border(AppTokens.primary, width: 1.6),
        errorBorder: _border(AppTokens.danger),
        focusedErrorBorder: _border(AppTokens.danger, width: 1.6),
      ),

      // Filled Button
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppTokens.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.rMd),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      // Outlined Button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTokens.primary,
          side: const BorderSide(color: AppTokens.primary, width: 1.4),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.rMd),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      // Card
      cardTheme: CardThemeData(
        color: AppTokens.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.rMd),
          side: const BorderSide(color: AppTokens.border),
        ),
      ),

      // Chip
      chipTheme: ChipThemeData(
        backgroundColor: AppTokens.primarySoft,
        side: BorderSide.none,
        labelStyle: const TextStyle(
          color: AppTokens.primaryDark,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.rSm),
        ),
      ),
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1.2}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTokens.rMd),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}



// =====================================================================
// DASHBOARD
// =====================================================================

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Mahasiswa> _daftarMahasiswa = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Mengambil data dari SQLite
  Future<void> _loadData() async {
    try {
      final dbHelper = DatabaseHelper.instance;

      // Ambil data mahasiswa dan mata kuliah
      var mahasiswa = await dbHelper.getAllMahasiswa();
      var mataKuliah = await dbHelper.getAllMataKuliah();

      // Isi data awal hanya jika kedua tabel kosong
      if (mahasiswa.isEmpty && mataKuliah.isEmpty) {
        final dataAwal = [
          Mahasiswa(
            id: '2023001',
            nim: '2023001',
            nama: 'Rina Amelia',
            prodi: 'Sistem Informasi',
            semester: 5,
            email: 'rina@contoh.ac.id',
            ipk: 3.50,
          ),
          Mahasiswa(
            id: '2023002',
            nim: '2023002',
            nama: 'Budi Santoso',
            prodi: 'Sistem Informasi',
            semester: 5,
            email: 'budi@contoh.ac.id',
            ipk: 3.45,
          ),
          Mahasiswa(
            id: '2023003',
            nim: '2023003',
            nama: 'Siti Rahma',
            prodi: 'Sistem Informasi',
            semester: 3,
            email: 'siti@contoh.ac.id',
            ipk: 3.60,
          ),
          Mahasiswa(
            id: '701240047',
            nim: '701240047',
            nama: 'Claudya Ayu Lestari',
            prodi: 'Sistem Informasi',
            semester: 5,
            email: 'claudya@contoh.ac.id',
            ipk: 3.75,
          ),
        ];

        for (final mhs in dataAwal) {
          await dbHelper.insertMahasiswa(mhs);
        }

        final mataKuliahAwal = [
          MataKuliah(
            id: 'MK001',
            kode: 'IF101',
            namaMk: 'Pemrograman Mobile',
            sks: 3,
            semester: 5,
            dosenPengampu: 'Dosen Pengampu 1',
          ),
          MataKuliah(
            id: 'MK002',
            kode: 'IF102',
            namaMk: 'Basis Data',
            sks: 3,
            semester: 5,
            dosenPengampu: 'Dosen Pengampu 2',
          ),
        ];

        for (final mk in mataKuliahAwal) {
          await dbHelper.insertMataKuliah(mk);
        }

        // Ambil kembali data setelah proses pengisian
        mahasiswa = await dbHelper.getAllMahasiswa();
      }

      if (!mounted) return;

      setState(() {
        _daftarMahasiswa = mahasiswa;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat data: $e';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan saat mengambil data mahasiswa.'),
          backgroundColor: AppTokens.danger,
        ),
      );
    }
  }

  // Membuka halaman tambah dan memuat ulang data setelah kembali
  Future<void> _bukaTambah() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const TambahMahasiswaPage(),
      ),
    );

    _loadData();
  }

  void _push(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Akademik'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {},
            tooltip: 'Notifikasi',
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaTambah,
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text(
          'Tambah',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _loadData,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    // Banner profil interaktif
                    _ProfilBanner(
                      onTap: () => _push(
                        context,
                        const ProfilPage(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Header daftar + badge jumlah
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'Daftar Mahasiswa',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTokens.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                        _CountBadge(count: _daftarMahasiswa.length),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // List kartu mahasiswa dari SQLite
                    ..._daftarMahasiswa.map((mhs) {
                      final data = mhs.toMap().map(
                        (key, value) => MapEntry(
                          key,
                          value.toString(),
                        ),
                      );

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _MahasiswaCard(
                          data: data,
                          onTap: () => _push(
                            context,
                            DetailMahasiswaPage(mahasiswa: data),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
    );
  }
}

// ---------------------------------------------------------------------
// Banner Profil (gradient indigo + interaktif)
// ---------------------------------------------------------------------
class _ProfilBanner extends StatelessWidget {
  const _ProfilBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.rLg),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTokens.primaryDark, AppTokens.primary, AppTokens.accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppTokens.rLg),
            boxShadow: [
              BoxShadow(
                color: AppTokens.primary.withOpacity(0.28),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.35), width: 1.5),
                ),
                child: const Icon(Icons.person_rounded, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profil Saya',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Identitas, keahlian, dan info pribadi',
                      style: TextStyle(color: Colors.white70, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Badge jumlah total
// ---------------------------------------------------------------------
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTokens.primarySoft,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.groups_rounded, size: 14, color: AppTokens.primaryDark),
          const SizedBox(width: 6),
          Text(
            '$count mahasiswa',
            style: const TextStyle(
              color: AppTokens.primaryDark,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Kartu mahasiswa
// ---------------------------------------------------------------------
class _MahasiswaCard extends StatelessWidget {
  const _MahasiswaCard({required this.data, required this.onTap});
  final Map<String, String> data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final initial = (data['nama'] ?? '?').substring(0, 1).toUpperCase();
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.rMd),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: AppTokens.primarySoft,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: AppTokens.primaryDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['nama'] ?? '-',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NIM ${data['nim'] ?? '-'}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTokens.bg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Smt ${data['semester'] ?? '-'}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// VALIDATOR (fungsi murni, mudah diuji)
// =====================================================================
class Validators {
  static String? nama(String? val) {
    final t = val?.trim() ?? '';
    if (t.isEmpty) return 'Nama wajib diisi';
    if (t.length < 3) return 'Nama minimal 3 huruf';
    return null;
  }

  static String? nim(String? val) {
    final t = val?.trim() ?? '';
    if (t.isEmpty) return 'NIM wajib diisi';
    if (!RegExp(r'^\d+$').hasMatch(t)) return 'NIM hanya boleh berisi angka';
    if (t.length < 7) return 'NIM minimal 7 digit';
    return null;
  }

  static String? email(String? val) {
    final t = val?.trim() ?? '';
    if (t.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(t)) {
      return 'Format email tidak valid (contoh: nama@kampus.ac.id)';
    }
    return null;
  }

  static String? semester(String? val) {
    final t = val?.trim() ?? '';
    if (t.isEmpty) return 'Semester wajib diisi';
    final n = int.tryParse(t);
    if (n == null) return 'Semester harus berupa angka';
    if (n < 1 || n > 14) return 'Semester harus antara 1 dan 14';
    return null;
  }
}

// =====================================================================
// FORM TAMBAH MAHASISWA
// =====================================================================
class TambahMahasiswaPage extends StatefulWidget {
  const TambahMahasiswaPage({super.key});

  @override
  State<TambahMahasiswaPage> createState() => _TambahMahasiswaPageState();
}

class _TambahMahasiswaPageState extends State<TambahMahasiswaPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaC = TextEditingController();
  final _nimC = TextEditingController();
  final _emailC = TextEditingController();
  final _semC = TextEditingController();
  final _namaF = FocusNode();

  AutovalidateMode _autoMode = AutovalidateMode.disabled;
  Map<String, String>? _pratinjau;

  @override
  void dispose() {
    _namaC.dispose();
    _nimC.dispose();
    _emailC.dispose();
    _semC.dispose();
    _namaF.dispose();
    super.dispose();
  }

  
Future<void> _simpan() async {
  FocusScope.of(context).unfocus();

  if (!_formKey.currentState!.validate()) {
    setState(() {
      _autoMode = AutovalidateMode.onUserInteraction;
    });

    _snack(
      'Periksa kembali isian yang ditandai merah.',
      AppTokens.danger,
    );
    return;
  }

  try {
    final mahasiswaBaru = Mahasiswa(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      nama: _namaC.text.trim(),
      nim: _nimC.text.trim(),
      prodi: 'Sistem Informasi',
      semester: int.parse(_semC.text.trim()),
      email: _emailC.text.trim(),
      ipk: 0.0,
    );

    await DatabaseHelper.instance.insertMahasiswa(mahasiswaBaru);

    if (!mounted) return;

    setState(() {
      _pratinjau = {
        'nama': mahasiswaBaru.nama,
        'nim': mahasiswaBaru.nim,
        'email': mahasiswaBaru.email,
        'semester': mahasiswaBaru.semester.toString(),
      };
    });

    _snack(
      'Data ${mahasiswaBaru.nama} berhasil disimpan ke SQLite!',
      AppTokens.success,
    );
  } catch (e) {
    if (!mounted) return;

    _snack(
      'Gagal menyimpan data: $e',
      AppTokens.danger,
    );
  }
}


  void _kosongkan() {
    _formKey.currentState!.reset();
    _namaC.clear();
    _nimC.clear();
    _emailC.clear();
    _semC.clear();
    setState(() {
      _pratinjau = null;
      _autoMode = AutovalidateMode.disabled;
    });
    _namaF.requestFocus();
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: color,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Mahasiswa')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: _autoMode,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Info banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTokens.primarySoft,
                  borderRadius: BorderRadius.circular(AppTokens.rMd),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppTokens.primaryDark, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Lengkapi data mahasiswa dengan benar. Semua kolom wajib diisi.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppTokens.primaryDark,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Nama
              const _FieldLabel('Nama Lengkap'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _namaC,
                focusNode: _namaF,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'mis. Rina Amelia',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: Validators.nama,
              ),
              const SizedBox(height: 16),

              // NIM
              const _FieldLabel('NIM'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nimC,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 12,
                decoration: const InputDecoration(
                  hintText: 'hanya angka, min. 7 digit',
                  prefixIcon: Icon(Icons.badge_outlined),
                  counterText: '',
                ),
                validator: Validators.nim,
              ),
              const SizedBox(height: 16),

              // Email
              const _FieldLabel('Email'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailC,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: 'nama@kampus.ac.id',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: Validators.email,
              ),
              const SizedBox(height: 16),

              // Semester
              const _FieldLabel('Semester'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _semC,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 2,
                decoration: const InputDecoration(
                  hintText: '1 sampai 14',
                  prefixIcon: Icon(Icons.school_outlined),
                  counterText: '',
                ),
                validator: Validators.semester,
                onFieldSubmitted: (_) => _simpan(),
              ),
              const SizedBox(height: 24),

              // Tombol
              FilledButton.icon(
                onPressed: _pratinjau == null ? _simpan : null,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Simpan Data'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _kosongkan,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Kosongkan'),
              ),

              // Pratinjau
              if (_pratinjau != null) ...[
                const SizedBox(height: 28),
                _PratinjauCard(data: _pratinjau!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Label field di atas input
// ---------------------------------------------------------------------
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppTokens.textPrimary,
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Kartu pratinjau hasil validasi
// ---------------------------------------------------------------------
class _PratinjauCard extends StatelessWidget {
  const _PratinjauCard({required this.data});
  final Map<String, String> data;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppTokens.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded, color: AppTokens.primary, size: 20),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Pratinjau Data Valid',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: AppTokens.border),
            const SizedBox(height: 12),
            _InfoRow(label: 'Nama', nilai: data['nama']!),
            _InfoRow(label: 'NIM', nilai: data['nim']!),
            _InfoRow(label: 'Email', nilai: data['email']!),
            _InfoRow(label: 'Semester', nilai: data['semester']!),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// DETAIL MAHASISWA
// =====================================================================
class DetailMahasiswaPage extends StatelessWidget {
  const DetailMahasiswaPage({super.key, required this.mahasiswa});
  final Map<String, String> mahasiswa;

  @override
  Widget build(BuildContext context) {
    final initial = (mahasiswa['nama'] ?? '?').substring(0, 1).toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Mahasiswa')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header gradient
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTokens.primaryDark, AppTokens.primary, AppTokens.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppTokens.rLg),
                boxShadow: [
                  BoxShadow(
                    color: AppTokens.primary.withOpacity(0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.4), width: 3),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppTokens.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    mahasiswa['nama'] ?? '-',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${mahasiswa['prodi'] ?? '-'} · Semester ${mahasiswa['semester'] ?? '-'}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section title
            const Text(
              'Informasi Mahasiswa',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTokens.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // Card info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _InfoRow(label: 'Nama', nilai: mahasiswa['nama'] ?? '-'),
                    const _RowDivider(),
                    _InfoRow(label: 'NIM', nilai: mahasiswa['nim'] ?? '-'),
                    const _RowDivider(),
                    _InfoRow(label: 'Program Studi', nilai: mahasiswa['prodi'] ?? '-'),
                    const _RowDivider(),
                    _InfoRow(label: 'Semester', nilai: mahasiswa['semester'] ?? '-'),
                    const _RowDivider(),
                    _InfoRow(label: 'Email', nilai: mahasiswa['email'] ?? '-'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Kembali ke Dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// PROFIL MAHASISWA
// =====================================================================
class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  static const Map<String, String> profil = {
    'Nama': 'Rina Amelia',
    'NIM': '2023001',
    'Program Studi': 'Sistem Informasi',
    'Semester': '5',
    'Email': 'rina@contoh.ac.id',
  };

  static const List<String> keahlian = ['Flutter', 'Basis Data', 'Desain UI'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Mahasiswa')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTokens.primaryDark, AppTokens.primary, AppTokens.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppTokens.rLg),
                boxShadow: [
                  BoxShadow(
                    color: AppTokens.primary.withOpacity(0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.4), width: 3),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 44,
                      color: AppTokens.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    profil['Nama']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${profil['NIM']} · ${profil['Program Studi']}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Identitas
            _SectionCard(
              title: 'Identitas',
              child: Column(
                children: [
                  for (final entry in profil.entries) ...[
                    _InfoRow(label: entry.key, nilai: entry.value),
                    if (entry.key != profil.keys.last) const _RowDivider(),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Keahlian — Chip
            _SectionCard(
              title: 'Keahlian',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final skill in keahlian)
                    Chip(
                      avatar: const Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: AppTokens.primary,
                      ),
                      label: Text(skill),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Card section (judul + body)
// ---------------------------------------------------------------------
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTokens.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// KOMPONEN BARIS INFO (konsisten di semua halaman)
// =====================================================================
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.nilai});
  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTokens.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              style: const TextStyle(
                fontSize: 14,
                color: AppTokens.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, color: AppTokens.border);
  }
}
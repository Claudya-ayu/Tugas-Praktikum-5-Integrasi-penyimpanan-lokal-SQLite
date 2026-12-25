
class Mahasiswa {
  final String id;
  final String nim;
  final String nama;
  final String prodi;
  final int semester;
  final String email;
  final double ipk;

  Mahasiswa({
    required this.id,
    required this.nim,
    required this.nama,
    required this.prodi,
    required this.semester,
    required this.email,
    required this.ipk,
  });

  // Mengubah objek Mahasiswa menjadi Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nim': nim,
      'nama': nama,
      'prodi': prodi,
      'semester': semester,
      'email': email,
      'ipk': ipk,
    };
  }

  // Mengubah Map dari database menjadi objek Mahasiswa
  factory Mahasiswa.fromMap(Map<String, dynamic> map) {
    return Mahasiswa(
      id: map['id'].toString(),
      nim: map['nim'].toString(),
      nama: map['nama'].toString(),
      prodi: map['prodi'].toString(),
      semester: map['semester'] as int,
      email: map['email'].toString(),
      ipk: (map['ipk'] as num).toDouble(),
    );
  }
}

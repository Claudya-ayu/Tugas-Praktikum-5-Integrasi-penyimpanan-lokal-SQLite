
class MataKuliah {
  final String id;
  final String kode;
  final String namaMk;
  final int sks;
  final int semester;
  final String dosenPengampu;

  MataKuliah({
    required this.id,
    required this.kode,
    required this.namaMk,
    required this.sks,
    required this.semester,
    required this.dosenPengampu,
  });

  // Mengubah objek MataKuliah menjadi Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kode': kode,
      'namaMk': namaMk,
      'sks': sks,
      'semester': semester,
      'dosenPengampu': dosenPengampu,
    };
  }

  // Mengubah Map dari database menjadi objek MataKuliah
  factory MataKuliah.fromMap(Map<String, dynamic> map) {
    return MataKuliah(
      id: map['id'].toString(),
      kode: map['kode'].toString(),
      namaMk: map['namaMk'].toString(),
      sks: map['sks'] as int,
      semester: map['semester'] as int,
      dosenPengampu: map['dosenPengampu'].toString(),
    );
  }
}

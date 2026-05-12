// Properti
class Task { 
  int? id; // pakai ? karena belom ada id saat pertama dibuat (nomor urut dari database)
  String title;
  String description;
  String dueDate;
  String category;
  bool isDone;

// Constructor
  Task ({
    this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.category,
    this.isDone = false, // default belum selesai
  });

// Mengubah objek task menjadi Map
  Map <String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate,
      'category': category,
      'isDone': isDone ? 1 : 0, // sqlite tidak kenal true/false maka diubah menjadi 1 atau 0
    };
  }

// Mengubah bentuk map kembali jadi object task 
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      dueDate: map['dueDate'],
      category: map['category'], 
      isDone: map['isDone'] == 1, // angka 1 dari DB diubah balik jadi true, selainnya false
    );
  }
}
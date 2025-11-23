import 'package:hive/hive.dart';

@HiveType(typeId: 2)
class NoteModel {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String title;
  
  @HiveField(2)
  final String body;
  
  @HiveField(3)
  final DateTime createdDate;
  
  @HiveField(4)
  final DateTime? updatedDate;

  NoteModel({
    required this.id,
    required this.title,
    required this.body,
    required this.createdDate,
    this.updatedDate,
  });

  NoteModel copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? createdDate,
    DateTime? updatedDate,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  factory NoteModel.createNew({
    required String title,
    required String body,
  }) {
    return NoteModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      body: body,
      createdDate: DateTime.now(),
    );
  }
}
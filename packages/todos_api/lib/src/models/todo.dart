import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:meta/meta.dart';
import 'package:uuid/uuid.dart';

// Dòng này báo cho Dart biết sẽ có một file tự động sinh ra chứa code JSON
part 'todo.g.dart';

@immutable
@JsonSerializable()
class Todo extends Equatable {
  // Constructor
  Todo({
    String? id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
  }) : assert(id == null || id.isNotEmpty, 'id không được là một chuỗi rỗng'),
       id = id ?? const Uuid().v4(); // Tự phát sinh ID nếu không truyền vào

  final String id;
  final String title;
  final String description;
  final bool isCompleted;

  // Hàm copy() huyền thoại: Giúp tạo ra một object Todo mới dựa trên object cũ nhưng thay đổi 1 vài field
  Todo copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  // 2 hàm phục vụ cho việc chuyển đổi JSON
  factory Todo.fromJson(Map<String, dynamic> json) => _$TodoFromJson(json);
  Map<String, dynamic> toJson() => _$TodoToJson(this);

  // Thằng Equatable cần hàm này để biết 2 object có bằng nhau hay không
  @override
  List<Object> get props => [id, title, description, isCompleted];
}

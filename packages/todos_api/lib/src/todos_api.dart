import 'package:todos_api/src/models/todo.dart';

/// Giao diện (Interface) quy định các chức năng bắt buộc phải có
/// để thao tác với dữ liệu Todo.
abstract class TodosApi {
  const TodosApi();

  /// Lấy danh sách tất cả Todos (trả về dưới dạng Stream để UI tự update)
  Stream<List<Todo>> getTodos();

  /// Lưu một Todo (có thể là tạo mới hoặc update)
  Future<void> saveTodo(Todo todo);

  /// Xóa một Todo dựa trên ID
  Future<void> deleteTodo(String id);

  /// Xóa tất cả các Todo đã hoàn thành
  Future<int> clearCompleted();

  /// Đánh dấu tất cả Todo là đã hoàn thành
  Future<int> completeAll({required bool isCompleted});
}

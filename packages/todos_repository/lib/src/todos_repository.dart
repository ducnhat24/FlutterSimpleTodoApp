import 'package:todos_api/todos_api.dart';

/// Lớp Repository quản lý các nghiệp vụ liên quan đến Todo.
class TodosRepository {
  // Nhận vào một thằng thực thi Hợp đồng (dependency injection)
  const TodosRepository({required TodosApi todosApi}) : _todosApi = todosApi;

  final TodosApi _todosApi;

  // --- Chuyển tiếp các yêu cầu xuống cho Data Provider xử lý ---

  /// Cung cấp Stream danh sách Todos
  Stream<List<Todo>> getTodos() => _todosApi.getTodos();

  /// Lưu Todo
  Future<void> saveTodo(Todo todo) => _todosApi.saveTodo(todo);

  /// Xóa Todo
  Future<void> deleteTodo(String id) => _todosApi.deleteTodo(id);

  /// Dọn dẹp các Todo đã xong
  Future<int> clearCompleted() => _todosApi.clearCompleted();

  /// Đánh dấu hoàn thành tất cả
  Future<int> completeAll({required bool isCompleted}) =>
      _todosApi.completeAll(isCompleted: isCompleted);
}

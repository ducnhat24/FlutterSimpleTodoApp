import 'package:todos_repository/todos_repository.dart';

enum TodosViewFilter { all, activeOnly, completedOnly }

// Viết thêm cái Extension này để xài cho sướng, đỡ phải if-else nhiều trên UI
extension TodosViewFilterX on TodosViewFilter {
  bool apply(Todo todo) {
    switch (this) {
      case TodosViewFilter.all:
        return true; // Lấy hết
      case TodosViewFilter.activeOnly:
        return !todo.isCompleted; // Chỉ lấy cái chưa xong
      case TodosViewFilter.completedOnly:
        return todo.isCompleted; // Chỉ lấy cái đã xong
    }
  }

  // Hàm này lọc ra một danh sách mới dựa trên trạng thái hiện tại
  Iterable<Todo> applyAll(Iterable<Todo> todos) {
    return todos.where(apply);
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:meta/meta.dart';
import 'package:rxdart/subjects.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todos_api/todos_api.dart';

/// Class này IMPLEMENTS (thực thi) cái hợp đồng TodosApi
class LocalStorageTodosApi extends TodosApi {
  LocalStorageTodosApi({
    required SharedPreferences plugin,
  }) : _plugin = plugin {
    // Khi app vừa mở lên, chạy hàm này để nạp dữ liệu cũ từ điện thoại lên
    _init();
  }

  final SharedPreferences _plugin;

  // Key để lưu vào SharedPreferences (giống tên file)
  @visibleForTesting
  static const kTodosCollectionKey = '__todos_collection_key__';

  // Đây chính là cái "loa phát thanh" của RxDart.
  // Nó lưu giữ danh sách Todo hiện tại và phát sóng (stream) cho UI nghe.
  final _todoStreamController = BehaviorSubject<List<Todo>>.seeded(const []);

  void _init() {
    // 1. Đọc chuỗi JSON từ bộ nhớ máy
    final todosJson = _plugin.getString(kTodosCollectionKey);
    if (todosJson != null) {
      // 2. Ép kiểu (Decode) chuỗi JSON thành List<dynamic>
      final todos =
          List<Map<dynamic, dynamic>>.from(
                json.decode(todosJson) as List,
              )
              // 3. Dùng hàm fromJson() hồi nãy mới tạo để biến thành List<Todo>
              .map(
                (jsonMap) => Todo.fromJson(Map<String, dynamic>.from(jsonMap)),
              )
              .toList();

      // 4. Bỏ danh sách vào loa phát thanh để stream đi
      _todoStreamController.add(todos);
    } else {
      _todoStreamController.add(const []);
    }
  }

  // --- THỰC THI CÁC HÀM TRONG HỢP ĐỒNG ---

  @override
  Stream<List<Todo>> getTodos() => _todoStreamController.asBroadcastStream();

  @override
  Future<void> saveTodo(Todo todo) {
    // Lấy danh sách hiện tại từ loa
    final todos = [..._todoStreamController.value];
    final todoIndex = todos.indexWhere((t) => t.id == todo.id);

    if (todoIndex >= 0) {
      // Nếu Todo đã tồn tại -> Update
      todos[todoIndex] = todo;
    } else {
      // Nếu chưa có -> Thêm mới
      todos.add(todo);
    }

    // Phát sóng danh sách mới lên loa
    _todoStreamController.add(todos);
    // Lưu lại xuống bộ nhớ máy (Encode thành chuỗi JSON)
    return _setValue(kTodosCollectionKey, json.encode(todos));
  }

  @override
  Future<void> deleteTodo(String id) async {
    final todos = [..._todoStreamController.value];
    final todoIndex = todos.indexWhere((t) => t.id == id);
    if (todoIndex == -1) {
      throw Exception('Todo not found'); // Báo lỗi nếu không tìm thấy
    }

    todos.removeAt(todoIndex);
    _todoStreamController.add(todos);
    return _setValue(kTodosCollectionKey, json.encode(todos));
  }

  @override
  Future<int> clearCompleted() async {
    final todos = [..._todoStreamController.value];
    final completedTodosAmount = todos.where((t) => t.isCompleted).length;
    // Lọc giữ lại những thằng chưa hoàn thành
    todos.removeWhere((t) => t.isCompleted);

    _todoStreamController.add(todos);
    await _setValue(kTodosCollectionKey, json.encode(todos));
    return completedTodosAmount;
  }

  @override
  Future<int> completeAll({required bool isCompleted}) async {
    final todos = [..._todoStreamController.value];
    final changedTodosAmount = todos
        .where((t) => t.isCompleted != isCompleted)
        .length;

    // Dùng hàm copyWith thần thánh để update trạng thái của tất cả
    final newTodos = [
      for (final todo in todos) todo.copyWith(isCompleted: isCompleted),
    ];

    _todoStreamController.add(newTodos);
    await _setValue(kTodosCollectionKey, json.encode(newTodos));
    return changedTodosAmount;
  }

  // Hàm hỗ trợ lưu chuỗi xuống SharedPreferences
  Future<void> _setValue(String key, String value) =>
      _plugin.setString(key, value);
}

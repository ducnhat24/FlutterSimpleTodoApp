import 'package:flutter/material.dart';
import 'package:local_storage_todos_api/local_storage_todos_api.dart';
import 'package:todos_repository/todos_repository.dart';

// Import file app.dart mình sắp tạo ở Bước 3
import 'app.dart';

void main() async {
  // Câu thần chú bắt buộc khi bạn muốn gọi Native API (như SharedPreferences)
  // TRƯỚC KHI hàm runApp() được chạy.
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Khởi tạo plugin bộ nhớ máy
  final sharedPreferences = await SharedPreferences.getInstance();

  // 2. Thuê anh "Thợ mỏ" và giao bộ nhớ máy cho ảnh xài
  final todosApi = LocalStorageTodosApi(plugin: sharedPreferences);

  // 3. Tuyển anh "Quản lý" và giao anh Thợ mỏ cho ảnh sai phái
  final todosRepository = TodosRepository(todosApi: todosApi);

  // 4. Khởi động giao diện App, nhét anh Quản lý vào ba lô mang theo
  runApp(App(todosRepository: todosRepository));
}

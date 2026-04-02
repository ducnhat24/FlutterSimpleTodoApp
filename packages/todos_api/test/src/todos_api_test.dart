// ignore_for_file: prefer_const_constructors
import 'package:test/test.dart';
import 'package:todos_api/todos_api.dart';

// 1. Tạo một thằng "đóng thế" kế thừa cái hợp đồng TodosApi
class TestTodosApi extends TodosApi {
  TestTodosApi() : super();

  // Bắt buộc phải override (code đại) mấy cái hàm trong hợp đồng để không bị lỗi
  @override
  Stream<List<Todo>> getTodos() => const Stream.empty();

  @override
  Future<void> saveTodo(Todo todo) async {}

  @override
  Future<void> deleteTodo(String id) async {}

  @override
  Future<int> clearCompleted() async => 0;

  @override
  Future<int> completeAll({required bool isCompleted}) async => 0;
}

void main() {
  group('TodosApi', () {
    test('can be constructed', () {
      // 2. Mình test khởi tạo thằng "đóng thế" thay vì cái abstract class
      expect(TestTodosApi.new, returnsNormally);
    });
  });
}
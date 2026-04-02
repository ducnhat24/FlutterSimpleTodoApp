// ignore_for_file: prefer_const_constructors
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:todos_api/todos_api.dart';
import 'package:todos_repository/todos_repository.dart';

// Tạo diễn viên đóng thế cho cái Hợp đồng
class MockTodosApi extends Mock implements TodosApi {}

void main() {
  group('TodosRepository', () {
    late TodosApi todosApi;

    setUp(() {
      todosApi = MockTodosApi();
    });

    test('can be instantiated', () {
      // Truyền thằng đóng thế vào là êm xuôi!
      expect(TodosRepository(todosApi: todosApi), isNotNull);
    });
  });
}

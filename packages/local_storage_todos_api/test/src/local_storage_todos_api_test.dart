// ignore_for_file: prefer_const_constructors
import 'package:flutter_test/flutter_test.dart';
import 'package:local_storage_todos_api/local_storage_todos_api.dart';
import 'package:mocktail/mocktail.dart';
// Đừng quên import SharedPreferences
import 'package:shared_preferences/shared_preferences.dart';

// 1. Chế tạo một thằng "đóng thế" của SharedPreferences
class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  group('LocalStorageTodosApi', () {
    // Khai báo biến
    late SharedPreferences plugin;

    // setUp: Hàm này sẽ tự động chạy TRƯỚC khi bắt đầu test
    setUp(() {
      plugin = MockSharedPreferences();
      // Dạy cho thằng đóng thế: "Hễ có ai gọi hàm getString lấy data, mày cứ trả về null cho tao (tức là chưa có data)"
      when(() => plugin.getString(any())).thenReturn(null);
    });

    test('can be instantiated', () {
      // 2. Nhét thằng đóng thế vào constructor, lỗi văng ngay lập tức!
      expect(LocalStorageTodosApi(plugin: plugin), isNotNull);
    });
  });
}

import 'package:bloc/bloc.dart';

// Khai báo 2 tab của ứng dụng
enum HomeTab { todos, stats }

// Cubit này chỉ làm đúng 1 việc: Lưu trữ và thay đổi trạng thái của Tab
class HomeCubit extends Cubit<HomeTab> {
  // Mặc định lúc mở app lên sẽ nằm ở tab Todos
  HomeCubit() : super(HomeTab.todos);

  // Hàm này được gọi khi người dùng bấm vào các icon bên dưới
  void setTab(HomeTab tab) => emit(tab);
}

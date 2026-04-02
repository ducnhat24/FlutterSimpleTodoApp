import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_todos/home/cubit/home_cubit.dart';
import 'package:flutter_todos/todos_overview/todos_overview.dart';
import 'package:flutter_todos/edit_todo/view/edit_todo_page.dart';
import 'package:flutter_todos/stats/view/stats_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Bơm HomeCubit vào cây Widget để các Widget con có thể xài
    return BlocProvider(create: (_) => HomeCubit(), child: const HomeView());
  }
}

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // Lắng nghe xem Cubit đang chỉ định tab nào
    final selectedTab = context.select((HomeCubit cubit) => cubit.state);

    return Scaffold(
      // Phần thân: Tùy vào tab được chọn mà hiện màn hình tương ứng
      body: IndexedStack(
        index: selectedTab.index,
        children: const [
          // Tạm thời để 2 cái chữ này, xíu mình sẽ thay bằng 2 màn hình thật
          TodosOverviewPage(),
          StatsPage(),
        ],
      ),
      // Nút dấu cộng to đùng lơ lửng
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        key: const Key(
          'homeView_addTodo_floatingActionButton',
        ), // Key để sau này test
        onPressed: () {
          // Chuyển trang sử dụng hàm route() mình vừa thiết kế
          Navigator.of(context).push(EditTodoPage.route());
        },
        child: const Icon(Icons.add),
      ),
      // Thanh điều hướng bên dưới
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _HomeTabButton(
              groupValue: selectedTab,
              value: HomeTab.todos,
              icon: const Icon(Icons.list_rounded),
            ),
            _HomeTabButton(
              groupValue: selectedTab,
              value: HomeTab.stats,
              icon: const Icon(Icons.show_chart_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget nhỏ dùng để vẽ 2 cái nút bên dưới
class _HomeTabButton extends StatelessWidget {
  const _HomeTabButton({
    required this.groupValue,
    required this.value,
    required this.icon,
  });

  final HomeTab groupValue;
  final HomeTab value;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => context.read<HomeCubit>().setTab(value),
      iconSize: 32,
      // Đổi màu xanh nếu nút đang được chọn
      color: groupValue == value
          ? Theme.of(context).colorScheme.secondary
          : null,
      icon: icon,
    );
  }
}

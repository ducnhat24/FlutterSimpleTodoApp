import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_todos/l10n/l10n.dart';
import 'package:flutter_todos/todos_overview/todos_overview.dart';
import 'package:todos_repository/todos_repository.dart';
import 'package:flutter_todos/edit_todo/view/edit_todo_page.dart';

// Import cái item mình vừa code ở Bước 1
import 'todo_list_tile.dart';

class TodosOverviewPage extends StatelessWidget {
  const TodosOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Vừa tạo BLoC xong là bắn Event yêu cầu lấy Data luôn
      create: (context) =>
          TodosOverviewBloc(todosRepository: context.read<TodosRepository>())
            ..add(TodosOverviewSubscriptionRequested()),
      child: const TodosOverviewView(),
    );
  }
}

class TodosOverviewView extends StatelessWidget {
  const TodosOverviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách công việc'),
        actions: [
          // Thêm cái Menu Lọc vào góc phải AppBar
          BlocBuilder<TodosOverviewBloc, TodosOverviewState>(
            builder: (context, state) {
              return PopupMenuButton<TodosViewFilter>(
                initialValue: state.filter,
                tooltip: 'Lọc công việc',
                onSelected: (filter) {
                  // Bắn event đổi Filter khi chọn menu
                  context.read<TodosOverviewBloc>().add(
                    TodosOverviewFilterChanged(filter),
                  );
                },
                itemBuilder: (BuildContext context) => [
                  const PopupMenuItem(
                    value: TodosViewFilter.all,
                    child: Text('Tất cả'),
                  ),
                  const PopupMenuItem(
                    value: TodosViewFilter.activeOnly,
                    child: Text('Đang làm'),
                  ),
                  const PopupMenuItem(
                    value: TodosViewFilter.completedOnly,
                    child: Text('Đã hoàn thành'),
                  ),
                ],
                icon: const Icon(Icons.filter_list_rounded),
              );
            },
          ),
        ],
      ),
      // BlocListener: Chỉ nghe chứ không vẽ UI. Hứng sự kiện để hiện thông báo (SnackBar)
      body: BlocListener<TodosOverviewBloc, TodosOverviewState>(
        listenWhen: (previous, current) =>
            previous.lastDeletedTodo != current.lastDeletedTodo &&
            current.lastDeletedTodo != null,
        listener: (context, state) {
          final deletedTodo = state.lastDeletedTodo!;
          final messenger = ScaffoldMessenger.of(context);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('Đã xóa "${deletedTodo.title}"'),
                action: SnackBarAction(
                  label: 'Hoàn tác',
                  onPressed: () {
                    // Bắn event ở đây nè:
                    context.read<TodosOverviewBloc>().add(
                      const TodosOverviewUndoDeletionRequested(),
                    );
                  },
                ),
              ),
            );
        },
        // BlocBuilder: Lắng nghe State và vẽ lại UI mỗi khi có thay đổi
        child: BlocBuilder<TodosOverviewBloc, TodosOverviewState>(
          builder: (context, state) {
            final todos = state.filteredTodos.toList();

            // Đang tải thì hiện vòng xoay
            if (state.todos.isEmpty) {
              if (state.status == TodosOverviewStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state.status != TodosOverviewStatus.success) {
                return const Center(child: Text('Lỗi khi tải dữ liệu'));
              } else {
                return const Center(
                  child: Text('Trống bốc. Bấm + để thêm việc nha!'),
                );
              }
            }

            // Có dữ liệu thì hiển thị danh sách
            return ListView.builder(
              itemCount: state.filteredTodos.length,
              itemBuilder: (context, index) {
                final todo = todos[index];
                return TodoListTile(
                  todo: todo,
                  // Khi user bấm vào cái ô Checkbox
                  onToggleCompleted: (isCompleted) {
                    context.read<TodosOverviewBloc>().add(
                      TodosOverviewTodoCompletionToggled(
                        todo: todo,
                        isCompleted: isCompleted,
                      ),
                    );
                  },
                  // Khi user quẹt ngang để xóa
                  onDismissed: (_) {
                    context.read<TodosOverviewBloc>().add(
                      TodosOverviewTodoDeleted(todo),
                    );
                  },
                  onTap: () {
                    Navigator.of(context).push(
                      EditTodoPage.route(
                        initialTodo: todo,
                      ), // Ném cái Todo cũ qua đây
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

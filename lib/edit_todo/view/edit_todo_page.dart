import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todos_repository/todos_repository.dart';
import '../bloc/edit_todo_bloc.dart';

class EditTodoPage extends StatelessWidget {
  const EditTodoPage({super.key});

  static Route<void> route({Todo? initialTodo}) {
    return MaterialPageRoute(
      builder: (context) => BlocProvider(
        create: (context) => EditTodoBloc(
          todosRepository: context.read<TodosRepository>(),
          initialTodo: initialTodo, // Truyền vào Bloc
        ),
        child: const EditTodoPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<EditTodoBloc>().state;
    final isEditing = state.initialTodo != null;
    // BlocListener lắng nghe trạng thái. Nếu success thì pop (quay về)
    return BlocListener<EditTodoBloc, EditTodoState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == EditTodoStatus.success) {
          Navigator.of(context).pop();
        } else if (state.status == EditTodoStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Lưu thất bại!')));
        }
      },
      child: Scaffold(
        // Đổi chữ trên AppBar tự động
        appBar: AppBar(
          title: Text(isEditing ? 'Sửa công việc' : 'Thêm việc mới'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextFormField(
                initialValue: state.title, // Hiện chữ cũ lên ô nhập
                decoration: const InputDecoration(hintText: 'Bạn cần làm gì?'),
                onChanged: (value) {
                  context.read<EditTodoBloc>().add(EditTodoTitleChanged(value));
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: state.description, // Hiện mô tả cũ lên ô nhập
                decoration: const InputDecoration(
                  hintText: 'Mô tả chi tiết (không bắt buộc)',
                ),
                maxLines: 3,
                onChanged: (value) {
                  context.read<EditTodoBloc>().add(
                    EditTodoDescriptionChanged(value),
                  );
                },
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () =>
              context.read<EditTodoBloc>().add(const EditTodoSubmitted()),
          child: const Icon(Icons.check),
        ),
      ),
    );
  }
}

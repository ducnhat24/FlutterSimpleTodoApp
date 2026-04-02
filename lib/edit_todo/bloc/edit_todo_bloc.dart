import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:todos_repository/todos_repository.dart';

// --- 1. EVENTS (Các sự kiện) ---
abstract class EditTodoEvent extends Equatable {
  const EditTodoEvent();
  @override
  List<Object> get props => [];
}

class EditTodoTitleChanged extends EditTodoEvent {
  const EditTodoTitleChanged(this.title);
  final String title;
  @override
  List<Object> get props => [title];
}

class EditTodoDescriptionChanged extends EditTodoEvent {
  const EditTodoDescriptionChanged(this.description);
  final String description;
  @override
  List<Object> get props => [description];
}

class EditTodoSubmitted extends EditTodoEvent {
  const EditTodoSubmitted();
}

// --- 2. STATE (Trạng thái dữ liệu) ---
enum EditTodoStatus { initial, loading, success, failure }

class EditTodoState extends Equatable {
  const EditTodoState({
    this.status = EditTodoStatus.initial,
    this.initialTodo, // Thêm dòng này để chứa Todo cũ nếu có
    this.title = '',
    this.description = '',
  });

  final EditTodoStatus status;
  final Todo? initialTodo; // Có thể null (nếu là thêm mới)
  final String title;
  final String description;

  EditTodoState copyWith({
    EditTodoStatus? status,
    Todo? initialTodo,
    String? title,
    String? description,
  }) {
    return EditTodoState(
      status: status ?? this.status,
      initialTodo: initialTodo ?? this.initialTodo,
      title: title ?? this.title,
      description: description ?? this.description,
    );
  }

  @override
  List<Object?> get props => [status, initialTodo, title, description];
}

// --- 3. BLOC (Xử lý logic) ---
class EditTodoBloc extends Bloc<EditTodoEvent, EditTodoState> {
  EditTodoBloc({
    required TodosRepository todosRepository,
    required Todo? initialTodo, // Nhận Todo từ màn hình trước truyền sang
  }) : _todosRepository = todosRepository,
       super(
         EditTodoState(
           initialTodo: initialTodo,
           // Nếu có Todo cũ thì điền sẵn title/description, không thì để trống
           title: initialTodo?.title ?? '',
           description: initialTodo?.description ?? '',
         ),
       ) {
    on<EditTodoTitleChanged>(_onTitleChanged);
    on<EditTodoDescriptionChanged>(_onDescriptionChanged);
    on<EditTodoSubmitted>(_onSubmitted);
  }
  final TodosRepository _todosRepository;

  void _onTitleChanged(
    EditTodoTitleChanged event,
    Emitter<EditTodoState> emit,
  ) {
    emit(state.copyWith(title: event.title));
  }

  void _onDescriptionChanged(
    EditTodoDescriptionChanged event,
    Emitter<EditTodoState> emit,
  ) {
    emit(state.copyWith(description: event.description));
  }

  Future<void> _onSubmitted(
    EditTodoSubmitted event,
    Emitter<EditTodoState> emit,
  ) async {
    if (state.title.trim().isEmpty) return;

    emit(state.copyWith(status: EditTodoStatus.loading));
    try {
      // QUAN TRỌNG: Kiểm tra xem đang Sửa hay Thêm
      final todo =
          state.initialTodo?.copyWith(
            title: state.title,
            description: state.description,
          ) ??
          Todo(title: state.title, description: state.description);

      await _todosRepository.saveTodo(todo);
      emit(state.copyWith(status: EditTodoStatus.success));
    } catch (e) {
      emit(state.copyWith(status: EditTodoStatus.failure));
    }
  }
}

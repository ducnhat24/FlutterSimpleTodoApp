import 'package:equatable/equatable.dart';
import 'package:flutter_todos/todos_overview/models/todos_view_filter.dart';
import 'package:todos_repository/todos_repository.dart';

abstract class TodosOverviewEvent extends Equatable {
  const TodosOverviewEvent();

  @override
  List<Object> get props => [];
}

// 1. Mở app lên -> Yêu cầu Stream dữ liệu từ Repository
class TodosOverviewSubscriptionRequested extends TodosOverviewEvent {}

// 2. User bấm nút Check/Uncheck vào 1 Todo
class TodosOverviewTodoCompletionToggled extends TodosOverviewEvent {
  const TodosOverviewTodoCompletionToggled({
    required this.todo,
    required this.isCompleted,
  });
  final Todo todo;
  final bool isCompleted;

  @override
  List<Object> get props => [todo, isCompleted];
}

// 3. User quẹt ngang để xóa Todo
class TodosOverviewTodoDeleted extends TodosOverviewEvent {
  const TodosOverviewTodoDeleted(this.todo);
  final Todo todo;

  @override
  List<Object> get props => [todo];
}

// 4. User bấm "Hoàn tác" (Undo) khi vừa lỡ tay xóa
class TodosOverviewUndoDeletionRequested extends TodosOverviewEvent {
  // Add the 'const' keyword here
  const TodosOverviewUndoDeletionRequested();
}

// 5. User chọn bộ lọc (Tất cả, Đã xong, Chưa xong)
class TodosOverviewFilterChanged extends TodosOverviewEvent {
  const TodosOverviewFilterChanged(this.filter);

  final TodosViewFilter filter;

  @override
  List<Object> get props => [filter];
}

// 6. User chọn "Đánh dấu tất cả là đã xong"
class TodosOverviewToggleAllRequested extends TodosOverviewEvent {}

// 7. User chọn "Xóa sạch các mục đã xong"
class TodosOverviewClearCompletedRequested extends TodosOverviewEvent {}

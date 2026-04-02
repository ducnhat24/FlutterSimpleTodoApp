import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:todos_repository/todos_repository.dart';

// --- EVENTS ---
abstract class StatsEvent extends Equatable {
  const StatsEvent();
  @override
  List<Object> get props => [];
}

class StatsSubscriptionRequested extends StatsEvent {}

// --- STATE ---
class StatsState extends Equatable {
  const StatsState({this.completedTodos = 0, this.activeTodos = 0});

  final int completedTodos;
  final int activeTodos;

  @override
  List<Object> get props => [completedTodos, activeTodos];
}

// --- BLOC ---
class StatsBloc extends Bloc<StatsEvent, StatsState> {
  StatsBloc({required TodosRepository todosRepository})
    : _todosRepository = todosRepository,
      super(const StatsState()) {
    on<StatsSubscriptionRequested>(_onSubscriptionRequested);
  }

  final TodosRepository _todosRepository;

  Future<void> _onSubscriptionRequested(
    StatsSubscriptionRequested event,
    Emitter<StatsState> emit,
  ) async {
    // Lắng nghe sự thay đổi từ Repository
    await emit.forEach<List<Todo>>(
      _todosRepository.getTodos(),
      onData: (todos) => StatsState(
        completedTodos: todos.where((t) => t.isCompleted).length,
        activeTodos: todos.where((t) => !t.isCompleted).length,
      ),
    );
  }
}

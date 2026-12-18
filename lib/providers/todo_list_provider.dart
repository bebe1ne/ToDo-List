import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/todo_item.dart';

final todoListProvider =
    AsyncNotifierProvider<TodoListNotifier, List<TodoItem>>(
      TodoListNotifier.new,
    );

class TodoListNotifier extends AsyncNotifier<List<TodoItem>> {
  static const _storageKey = 'todo_items_v1';

  @override
  Future<List<TodoItem>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return const <TodoItem>[];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const <TodoItem>[];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(TodoItem.fromJson)
          .toList();
    } catch (_) {
      return const <TodoItem>[];
    }
  }

  Future<void> _persist(List<TodoItem> todos) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(todos.map((todo) => todo.toJson()).toList()),
    );
  }

  Future<void> addTodo({required String title, String? description}) async {
    final current = state.value ?? const <TodoItem>[];
    final now = DateTime.now();
    final todo = TodoItem(
      id: now.microsecondsSinceEpoch.toString(),
      title: title,
      description: description,
      createdAt: now,
    );
    final next = <TodoItem>[todo, ...current];
    state = AsyncData(next);
    await _persist(next);
  }

  Future<void> toggleTodo(String id) async {
    final current = state.value ?? const <TodoItem>[];
    final index = current.indexWhere((todo) => todo.id == id);
    if (index == -1) {
      return;
    }
    final next = List<TodoItem>.of(current);
    next[index] = next[index].copyWith(isCompleted: !next[index].isCompleted);
    state = AsyncData(next);
    await _persist(next);
  }

  Future<void> updateTodo(TodoItem updated) async {
    final current = state.value ?? const <TodoItem>[];
    final index = current.indexWhere((todo) => todo.id == updated.id);
    if (index == -1) {
      return;
    }
    final next = List<TodoItem>.of(current)..[index] = updated;
    state = AsyncData(next);
    await _persist(next);
  }
}

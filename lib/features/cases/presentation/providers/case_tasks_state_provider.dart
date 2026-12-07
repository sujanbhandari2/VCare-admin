import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:vcare_admin/features/cases/domain/entities/case_task.dart';
import 'package:vcare_admin/features/cases/presentation/providers/case_repository_provider.dart';
import 'package:vcare_admin/features/cases/presentation/state/case_tasks_state.dart';
import 'package:vcare_admin/features/my_tasks/presentation/providers/my_tasks_list_state_provider.dart';
import 'package:vcare_admin/shared/utils/network_error_message.dart';

part 'case_tasks_state_provider.g.dart';

@Riverpod(keepAlive: true)
class CaseTasksState extends _$CaseTasksState {
  int _generation = 0;

  @override
  CaseTasksStateData build(String caseId) => const CaseTasksStateData();

  Future<void> fetchTasks({
    bool forceRefresh = true,
    CancelToken? cancelToken,
  }) async {
    final generation = ++_generation;

    if (ref.mounted) {
      state = state.loading();
    }

    final response = await ref.read(caseTaskRepositoryProvider).fetchTasks(
      caseId,
      cancelToken: cancelToken,
      forceRefresh: forceRefresh,
    );

    if (!ref.mounted || generation != _generation) return;

    response.when(
      failure: (error) {
        if (ref.mounted && generation == _generation) {
          state = state.failure(error.userMessage);
        }
      },
      success: (tasks) {
        if (ref.mounted && generation == _generation) {
          state = state.success(tasks);
        }
      },
    );
  }

  /// Marks a task done from the list checkbox (web `handleMarkComplete`).
  ///
  /// Re-fetches the case tasks and refreshes the My Tasks queue, preview and
  /// dashboard so every surface agrees.
  Future<void> completeTask({
    required String taskId,
    void Function(bool success, String? error)? onCompleted,
  }) async {
    if (state.mutating) return;

    final task = state.tasks.where((item) => item.id == taskId).firstOrNull;
    if (task == null || task.status == CaseTaskStatus.done) return;

    if (ref.mounted) {
      state = state.mutationLoading();
    }

    final response = await ref
        .read(caseTaskRepositoryProvider)
        .completeTask(taskId);

    await response.when(
      failure: (error) async {
        if (ref.mounted) {
          state = state.mutationFailure(error.userMessage);
        }
        onCompleted?.call(false, error.userMessage);
      },
      success: (_) async {
        await fetchTasks(forceRefresh: true);
        await syncTaskQueues();
        if (ref.mounted) {
          state = state.mutationIdle();
        }
        onCompleted?.call(true, null);
      },
    );
  }

  /// Refreshes My Tasks lists and the dashboard after a task changed.
  Future<void> syncTaskQueues() async {
    if (!ref.mounted) return;
    await ref.read(myTasksListStateProvider.notifier).syncAfterMutation();
  }
}

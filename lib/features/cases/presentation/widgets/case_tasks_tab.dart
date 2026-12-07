import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'package:vcare_admin/core/styles/vcare_theme.dart';
import 'package:vcare_admin/features/cases/domain/entities/case_task.dart';
import 'package:vcare_admin/features/cases/presentation/providers/case_detail_state_provider.dart';
import 'package:vcare_admin/features/cases/presentation/providers/case_tasks_state_provider.dart';
import 'package:vcare_admin/features/cases/presentation/widgets/case_task_status_badge.dart';
import 'package:vcare_admin/features/cases/utils/case_utils.dart';
import 'package:vcare_admin/features/my_tasks/domain/entities/my_task_link_context.dart';
import 'package:vcare_admin/features/my_tasks/presentation/widgets/my_task_create_edit_sheet.dart';
import 'package:vcare_admin/features/my_tasks/presentation/widgets/my_task_detail_sheet.dart';
import 'package:vcare_admin/shared/utils/extension_functions.dart';
import 'package:vcare_admin/shared/widgets/vcare_empty_state_card.dart';
import 'package:vcare_admin/shared/widgets/vcare_error_state_panel.dart';
import 'package:vcare_admin/shared/widgets/vcare_refresh_scroll_view.dart';
import 'package:vcare_admin/shared/widgets/vcare_toast.dart';
import 'package:vcare_admin/core/styles/vcare_radius.dart';

/// Tasks tab with progress bar. Create / view / edit reuse the My Tasks
/// sheets so the case flow matches the web case drawer.
class CaseTasksTab extends ConsumerWidget {
  const CaseTasksTab({
    super.key,
    required this.caseId,
    required this.clientId,
    this.onRefresh,
  });

  final String caseId;
  final String clientId;
  final Future<void> Function()? onRefresh;

  Future<void> _createTask(BuildContext context, WidgetRef ref) async {
    final detail = ref.read(caseDetailStateProvider(caseId)).data;
    final title = detail?.title.trim() ?? '';
    final clientName = detail == null
        ? null
        : '${detail.client.firstName} ${detail.client.lastName}'.trim();

    final created = await MyTaskCreateEditSheet.show(
      context,
      link: MyTaskLinkContext(
        category: caseTaskCategory,
        categoryReferenceId: caseId,
        clientId: clientId,
        clientName: clientName,
        initialTitle: title.isEmpty ? null : 'Case follow-up: $title',
        initialDescription: detail?.description,
      ),
    );
    if (created == true) {
      await ref.read(caseTasksStateProvider(caseId).notifier).fetchTasks();
    }
  }

  Future<void> _openTask(
    BuildContext context,
    WidgetRef ref,
    CaseTask task,
  ) async {
    final notifier = ref.read(caseTasksStateProvider(caseId).notifier);
    await MyTaskDetailSheet.show(
      context,
      taskId: task.id,
      onChanged: () => notifier.fetchTasks(),
    );
  }

  Future<void> _completeTask(
    BuildContext context,
    WidgetRef ref,
    CaseTask task,
  ) {
    return ref.read(caseTasksStateProvider(caseId).notifier).completeTask(
      taskId: task.id,
      onCompleted: (success, error) {
        if (!context.mounted) return;
        if (success) {
          context.showVcareToast(
            title: 'Task completed',
            variant: VcareToastVariant.success,
          );
          return;
        }
        context.showVcareToast(
          title: 'Unable to complete task',
          description: error,
          variant: VcareToastVariant.destructive,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vcare = context.vcare;
    final state = ref.watch(caseTasksStateProvider(caseId));
    final total = state.tasks.length;
    final completed = state.completedCount;
    final progress = total == 0 ? 0.0 : completed / total;

    final listView = ListView(
      physics: VcareRefreshScrollView.physics,
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        context.mobileShellBottomContentPadding,
      ),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            onPressed: state.mutating ? null : () => _createTask(context, ref),
            icon: const Icon(LucideIcons.plus, size: 14),
            label: const Text('Create Task'),
            style: OutlinedButton.styleFrom(
              foregroundColor: vcare.mutedForeground,
              side: BorderSide(color: vcare.border),
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(borderRadius: VCareRadius.mdAll),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (total > 0) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: vcare.muted,
              borderRadius: VCareRadius.lgAll,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$completed of $total ${total == 1 ? 'task' : 'tasks'}'
                        ' done',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: vcare.mutedForeground,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: VCareRadius.fullAll,
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: vcare.border,
                    color: context.vcare.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (state.isInitialLoading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Text(
                'Loading tasks...',
                style: TextStyle(
                  fontSize: 13,
                  color: vcare.mutedForeground,
                ),
              ),
            ),
          )
        else if (state.error != null && state.tasks.isEmpty)
          VcareInlineErrorCard(
            message: state.error ?? 'Unable to load tasks.',
            onRetry: () =>
                ref.read(caseTasksStateProvider(caseId).notifier).fetchTasks(),
          )
        else if (state.tasks.isEmpty)
          const VcareEmptyStateCard(
            icon: LucideIcons.checkSquare,
            title: 'No tasks yet',
            description: 'Create a task to track work on this case.',
          )
        else
          for (var i = 0; i < state.tasks.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _CaseTaskRow(
              task: state.tasks[i],
              busy: state.mutating,
              onTap: () => _openTask(context, ref, state.tasks[i]),
              onComplete: () => _completeTask(context, ref, state.tasks[i]),
            ),
          ],
      ],
    );

    if (onRefresh == null) return listView;
    return RefreshIndicator(onRefresh: onRefresh!, child: listView);
  }
}

class _CaseTaskRow extends StatelessWidget {
  const _CaseTaskRow({
    required this.task,
    required this.onTap,
    required this.onComplete,
    this.busy = false,
  });

  final CaseTask task;
  final VoidCallback onTap;
  final VoidCallback onComplete;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;
    final done = task.status == CaseTaskStatus.done || task.completed;
    final dueDate = task.dueDate?.trim() ?? '';

    return Material(
      color: done ? vcare.successScale.s50 : vcare.card,
      shape: RoundedRectangleBorder(
        borderRadius: VCareRadius.lgAll,
        side: BorderSide(
          color: done ? vcare.successScale.s200 : vcare.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Web checkbox: completes an open task; disabled once done.
              InkWell(
                onTap: done || busy ? null : onComplete,
                customBorder: const CircleBorder(),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    done ? LucideIcons.checkSquare : LucideIcons.square,
                    size: 18,
                    color: done ? context.vcare.success : vcare.mutedForeground,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done ? vcare.mutedForeground : null,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _TaskMeta(
                          icon: LucideIcons.user,
                          label: task.assignee.trim().isEmpty
                              ? 'Unassigned'
                              : task.assignee,
                        ),
                        if (dueDate.isNotEmpty)
                          _TaskMeta(
                            icon: LucideIcons.clock,
                            label: formatTaskDueDate(dueDate),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CaseTaskStatusBadge(status: task.status),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskMeta extends StatelessWidget {
  const _TaskMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final vcare = context.vcare;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: vcare.mutedForeground),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: vcare.mutedForeground),
        ),
      ],
    );
  }
}

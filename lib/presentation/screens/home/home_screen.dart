import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/task/task_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import 'widgets/task_item.dart';
import 'widgets/add_edit_task_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(const TasksFetched());
  }

  void _showAddTaskSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<TaskBloc>(),
        child: const AddEditTaskSheet(),
      ),
    );
  }

  void _onSignOut() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign Out',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<TaskBloc>().add(const TasksCleared());
              context.read<AuthBloc>().add(const AuthSignOutRequested());
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            );
            // Reload after error
            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) {
                // ignore: use_build_context_synchronously
                context.read<TaskBloc>().add(const TasksFetched());
              }
            });
          }
        },
        child: SafeArea(
          child: Responsive.isDesktop(context) || Responsive.isTablet(context)
              ? _buildWideLayout()
              : _buildMobileLayout(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Task',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildWideLayout() {
    return Row(
      children: [
        // Left sidebar
        Container(
          width: 280,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(right: BorderSide(color: AppTheme.divider)),
          ),
          child: _buildSidebar(),
        ),
        // Main content
        Expanded(child: _buildMainContent()),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return _buildMainContent();
  }

  Widget _buildSidebar() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final user =
            authState is AuthAuthenticated ? authState.user : null;

        return Column(
          children: [
            // User info
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                    child: Text(
                      user?.displayName?.isNotEmpty == true
                          ? user!.displayName![0].toUpperCase()
                          : user?.email?[0].toUpperCase() ?? 'U',
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?.displayName ?? 'User',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    user?.email ?? '',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            const Divider(),

            // Stats
            BlocBuilder<TaskBloc, TaskState>(
              builder: (ctx, taskState) {
                int total = 0, completed = 0, active = 0;
                if (taskState is TaskLoaded) {
                  total = taskState.totalCount;
                  completed = taskState.completedCount;
                  active = taskState.activeCount;
                }
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _StatRow(label: 'Total Tasks', value: total),
                      _StatRow(label: 'Active', value: active),
                      _StatRow(
                          label: 'Completed',
                          value: completed,
                          color: AppTheme.success),
                    ],
                  ),
                );
              },
            ),

            const Spacer(),

            // Sign out
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextButton.icon(
                onPressed: _onSignOut,
                icon: const Icon(Icons.logout_rounded, color: AppTheme.error),
                label: const Text('Sign Out',
                    style: TextStyle(color: AppTheme.error)),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMainContent() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildHeader()),
        SliverToBoxAdapter(child: _buildFilterTabs()),
        SliverToBoxAdapter(
          child: BlocBuilder<TaskBloc, TaskState>(
            builder: (context, state) {
              if (state is TaskLoading) {
                return const Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: Center(
                    child: CircularProgressIndicator(color: AppTheme.primary),
                  ),
                );
              }

              if (state is TaskLoaded || state is TaskOperationLoading) {
                final tasks = state is TaskLoaded
                    ? state.filteredTasks
                    : (state as TaskOperationLoading).tasks;
                final isLoading = state is TaskOperationLoading;

                if (tasks.isEmpty) {
                  return _buildEmptyState(state is TaskLoaded ? state.filter : TaskFilter.all);
                }

                return Stack(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: Responsive.pagePadding(context).left,
                        vertical: 8,
                      ).copyWith(bottom: 100),
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: tasks.length,
                        itemBuilder: (_, i) => TaskItem(task: tasks[i]),
                      ),
                    ),
                    if (isLoading)
                      const Positioned(
                        top: 8,
                        left: 0,
                        right: 0,
                        child: LinearProgressIndicator(
                          color: AppTheme.primary,
                          backgroundColor: Colors.transparent,
                        ),
                      ),
                  ],
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.pagePadding(context).left,
        vertical: 20,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    final name = state is AuthAuthenticated
                        ? state.user?.displayName?.split(' ').first ?? 'there'
                        : 'there';
                    return Text(
                      'Hey, $name',
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context, 24),
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    );
                  },
                ),
                BlocBuilder<TaskBloc, TaskState>(
                  builder: (context, state) {
                    if (state is TaskLoaded) {
                      final active = state.activeCount;
                      return Text(
                        active == 0
                            ? 'All tasks completed!'
                            : '$active task${active > 1 ? 's' : ''} remaining',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
          if (Responsive.isMobile(context)) ...[
            IconButton(
              onPressed: () => context
                  .read<TaskBloc>()
                  .add(const TasksFetched()),
              icon: const Icon(Icons.refresh_rounded,
                  color: AppTheme.textSecondary),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded,
                  color: AppTheme.textSecondary),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              onSelected: (v) {
                if (v == 'signout') _onSignOut();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'signout',
                  child: Row(
                    children: [
                      Icon(Icons.logout_rounded,
                          color: AppTheme.error, size: 20),
                      SizedBox(width: 10),
                      Text('Sign Out',
                          style: TextStyle(color: AppTheme.error)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        TaskFilter currentFilter = TaskFilter.all;
        int total = 0, active = 0, completed = 0;

        if (state is TaskLoaded) {
          currentFilter = state.filter;
          total = state.totalCount;
          active = state.activeCount;
          completed = state.completedCount;
        }

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.pagePadding(context).left,
          ).copyWith(bottom: 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  count: total,
                  isSelected: currentFilter == TaskFilter.all,
                  onTap: () => context
                      .read<TaskBloc>()
                      .add(const TaskFilterChanged(TaskFilter.all)),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Active',
                  count: active,
                  isSelected: currentFilter == TaskFilter.active,
                  onTap: () => context
                      .read<TaskBloc>()
                      .add(const TaskFilterChanged(TaskFilter.active)),
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Completed',
                  count: completed,
                  isSelected: currentFilter == TaskFilter.completed,
                  onTap: () => context
                      .read<TaskBloc>()
                      .add(const TaskFilterChanged(TaskFilter.completed)),
                  color: AppTheme.success,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(TaskFilter filter) {
    String title, subtitle;
    IconData icon;

    switch (filter) {
      case TaskFilter.completed:
        icon = Icons.check_circle_outline_rounded;
        title = 'No completed tasks';
        subtitle = 'Complete a task to see it here';
        break;
      case TaskFilter.active:
        icon = Icons.celebration_rounded;
        title = 'All done!';
        subtitle = 'You have no active tasks. Great job!';
        break;
      default:
        icon = Icons.task_alt_rounded;
        title = 'No tasks yet';
        subtitle = 'Tap the button below to add your first task';
    }

    return SizedBox(
      height: 400,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: AppTheme.primary),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
    this.color = AppTheme.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.divider,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.25)
                    : AppTheme.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final int value;
  final Color? color;

  const _StatRow({
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          Text(
            '$value',
            style: TextStyle(
              color: color ?? AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../config/routes.dart';
import '../providers/task_provider.dart';
import '../providers/team_provider.dart';
import '../providers/notification_provider.dart';
import '../models/task_model.dart';
import '../widgets/task_card.dart';
import '../widgets/team_member_card.dart';
import '../widgets/notification_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<TaskProvider>().loadTasks();
    await context.read<TeamProvider>().loadMembers();
    await context.read<NotificationProvider>().loadNotifications();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Dashboard'),
        automaticallyImplyLeading: false,
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, notifProvider, _) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {
                      _tabController.animateTo(2);
                    },
                  ),
                  if (notifProvider.unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          notifProvider.unreadCount.toString(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.profile);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search tasks, members...',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: AppTheme.textSecondary),
                            onPressed: () {
                              _searchController.clear();
                              context.read<TaskProvider>().setSearchQuery('');
                              context.read<TeamProvider>().setSearchQuery('');
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    context.read<TaskProvider>().setSearchQuery(value);
                    context.read<TeamProvider>().setSearchQuery(value);
                    setState(() {});
                  },
                ),
                const SizedBox(height: 16),
                Consumer<TaskProvider>(
                  builder: (context, taskProvider, _) {
                    return Row(
                      children: [
                        _buildStatCard(
                          'To Do',
                          taskProvider.todoCount.toString(),
                          Colors.blue,
                        ),
                        const SizedBox(width: 12),
                        _buildStatCard(
                          'In Progress',
                          taskProvider.inProgressCount.toString(),
                          AppTheme.warningColor,
                        ),
                        const SizedBox(width: 12),
                        _buildStatCard(
                          'Done',
                          taskProvider.doneCount.toString(),
                          AppTheme.successColor,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade800),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'My Tasks'),
                Tab(text: 'Team'),
                Tab(text: 'Notifications'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTasksTab(),
                _buildTeamTab(),
                _buildNotificationsTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.taskCreation);
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksTab() {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, _) {
        if (taskProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final tasks = taskProvider.tasks;

        if (tasks.isEmpty) {
          return _buildEmptyState(
            icon: Icons.task_alt,
            title: 'No Tasks Found',
            subtitle: 'Create a new task to get started',
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _buildFilterChip(
                      'All',
                      taskProvider.statusFilter == null,
                      () => taskProvider.setStatusFilter(null),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildFilterChip(
                      'To Do',
                      taskProvider.statusFilter == TaskStatus.todo,
                      () => taskProvider.setStatusFilter(TaskStatus.todo),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildFilterChip(
                      'In Progress',
                      taskProvider.statusFilter == TaskStatus.inProgress,
                      () => taskProvider.setStatusFilter(TaskStatus.inProgress),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildFilterChip(
                      'Done',
                      taskProvider.statusFilter == TaskStatus.done,
                      () => taskProvider.setStatusFilter(TaskStatus.done),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => taskProvider.loadTasks(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    return TaskCard(
                      task: tasks[index],
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.taskEdit,
                          arguments: tasks[index],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : AppTheme.cardColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildTeamTab() {
    return Consumer<TeamProvider>(
      builder: (context, teamProvider, _) {
        if (teamProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final members = teamProvider.members;

        if (members.isEmpty) {
          return _buildEmptyState(
            icon: Icons.people,
            title: 'No Team Members',
            subtitle: 'Add team members to get started',
          );
        }

        return RefreshIndicator(
          onRefresh: () => teamProvider.loadMembers(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: members.length,
            itemBuilder: (context, index) {
              return TeamMemberCard(
                member: members[index],
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.teamMemberProfile,
                    arguments: members[index],
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildNotificationsTab() {
    return Consumer<NotificationProvider>(
      builder: (context, notifProvider, _) {
        if (notifProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final notifications = notifProvider.notifications;

        if (notifications.isEmpty) {
          return _buildEmptyState(
            icon: Icons.notifications_none,
            title: 'No Notifications',
            subtitle: 'You\'re all caught up!',
          );
        }

        return Column(
          children: [
            if (notifProvider.unreadCount > 0)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${notifProvider.unreadCount} unread notifications',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () => notifProvider.markAllAsRead(),
                      child: const Text('Mark all as read'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => notifProvider.loadNotifications(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    return NotificationCard(
                      notification: notifications[index],
                      onTap: () {
                        notifProvider.markAsRead(notifications[index].id);
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: AppTheme.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
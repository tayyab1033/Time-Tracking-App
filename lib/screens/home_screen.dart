import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';
import '../providers/time_entry_provider.dart';
import 'add_time_entry_screen.dart';
import 'project_task_management_screen.dart';
import '../models/time_entry.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, child) {
        // Group entries by Project for better view? Or just flat list?
        // Let's do grouping by Project as per user story "Group my time by projects"
        
        final groupedEntries = groupBy(
          provider.timeEntries,
          (TimeEntry e) => e.projectId,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Time Tracker'),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                tooltip: 'Manage Projects',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ProjectTaskManagementScreen()),
                  );
                },
              ),
            ],
          ),
          body: provider.timeEntries.isEmpty
              ? const Center(child: Text('No time entries yet.'))
              : ListView.builder(
                  itemCount: groupedEntries.length,
                  itemBuilder: (context, index) {
                    final projectId = groupedEntries.keys.elementAt(index);
                    final entries = groupedEntries[projectId]!;
                    final project = provider.getProjectById(projectId);
                    final projectName = project?.name ?? 'Unknown Project';

                    final totalDuration = entries.fold(0.0, (sum, e) => sum + e.duration);

                    return Card(
                      margin: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12.0),
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            width: double.infinity,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  projectName,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  'Total: ${totalDuration.toStringAsFixed(1)} h',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          ...entries.map((entry) {
                            final task = provider.getTaskById(entry.taskId);
                            return Dismissible(
                              key: Key(entry.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 16),
                                child: const Icon(Icons.delete, color: Colors.white),
                              ),
                              onDismissed: (_) {
                                provider.deleteTimeEntry(entry.id);
                              },
                              child: ListTile(
                                title: Text(task?.name ?? 'Unknown Task'),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                     if (entry.notes.isNotEmpty) Text(entry.notes),
                                     Text(DateFormat.yMMMd().format(entry.date), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                                trailing: Text('${entry.duration.toStringAsFixed(1)} h'),
                              ),
                            );
                          }),
                        ],
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              if (provider.projects.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please create a project first!')),
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddTimeEntryScreen()),
              );
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}

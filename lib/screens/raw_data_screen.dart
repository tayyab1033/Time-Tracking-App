import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/time_entry_provider.dart';

class RawDataScreen extends StatelessWidget {
  const RawDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TimeEntryProvider>(context);
    
    // Construct a map representing the full storage state
    final Map<String, dynamic> rawData = {
      'projects': provider.projects.map((e) => e.toJson()).toList(),
      'tasks': provider.tasks.map((e) => e.toJson()).toList(),
      'timeEntries': provider.timeEntries.map((e) => e.toJson()).toList(),
    };

    final String jsonString = const JsonEncoder.withIndent('  ').convert(rawData);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Raw Data (LocalStorage)'),
      ),
      body: Container(
        padding: const EdgeInsets.all(16.0),
        width: double.infinity,
        child: SingleChildScrollView(
          child: SelectableText(
            jsonString,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

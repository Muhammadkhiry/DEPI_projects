import 'package:flutter/material.dart';

import 'add_record_sheet.dart';
import '../../data/models/medical_record_model.dart';
import '../../data/repositories/records_repository.dart';

class MedicalRecordsView extends StatefulWidget {
  const MedicalRecordsView({super.key});

  @override
  State<MedicalRecordsView> createState() => _MedicalRecordsViewState();
}

class _MedicalRecordsViewState extends State<MedicalRecordsView> {
  final RecordsRepository _repository = RecordsRepository();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<MedicalRecordModel>> _recordsFuture;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  void _loadRecords() {
    _recordsFuture = _repository.getRecords();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<MedicalRecordModel> _filterRecords(List<MedicalRecordModel> records) {
    if (_searchQuery.isEmpty) {
      return records;
    }

    final query = _searchQuery.toLowerCase();

    return records.where((record) {
      return record.title.toLowerCase().contains(query) ||
          record.category.toLowerCase().contains(query);
    }).toList();
  }

  void _showRecordDetails(MedicalRecordModel record) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(record.title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Category: ${record.category}'),
                const SizedBox(height: 8),
                Text('Doctor: ${record.doctorName ?? 'Not found'}'),
                const SizedBox(height: 8),
                Text('Date: ${record.recordDate ?? 'Not found'}'),
                const SizedBox(height: 8),
                Text('Amount: ${record.amount?.toString() ?? 'Not found'}'),
                const SizedBox(height: 8),
                Text('Notes: ${record.notes ?? 'No notes'}'),
                const SizedBox(height: 16),
                Image.network(
                  record.fileUrl,
                  height: 250,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Text('Could not load the document image.');
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () async {
                // Capture these before any await.
                final detailsNavigator = Navigator.of(dialogContext);
                final messenger = ScaffoldMessenger.of(context);

                final confirm = await showDialog<bool>(
                  context: dialogContext,
                  builder: (confirmContext) {
                    return AlertDialog(
                      title: const Text('Delete Record'),
                      content: const Text(
                        'Are you sure you want to delete this record?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(confirmContext).pop(false);
                          },
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(confirmContext).pop(true);
                          },
                          child: const Text('Delete'),
                        ),
                      ],
                    );
                  },
                );

                if (!mounted || !dialogContext.mounted) {
                  return;
                }

                if (confirm != true) {
                  return;
                }

                try {
                  await _repository.deleteRecord(record.id);

                  // Check that the screen and details dialog
                  // still exist before updating or closing them.
                  if (!mounted || !dialogContext.mounted) {
                    return;
                  }

                  setState(() {
                    _loadRecords();
                  });

                  // Close the details dialog.
                  detailsNavigator.pop();

                  // Show the message using the messenger
                  // captured before the async operation.
                  if (messenger.mounted) {
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Record deleted')),
                    );
                  }
                } catch (e) {
                  if (!mounted || !dialogContext.mounted) {
                    return;
                  }

                  if (messenger.mounted) {
                    messenger.showSnackBar(
                      SnackBar(content: Text('Could not delete record: $e')),
                    );
                  }
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Records'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Record',
            onPressed: () async {
              await showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (context) {
                  return const AddRecordSheet();
                },
              );

              if (!mounted) return;

              setState(() {
                _loadRecords();
              });
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(65),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search medical records...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                filled: true,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<MedicalRecordModel>>(
        future: _recordsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Error: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final records = _filterRecords(snapshot.data ?? []);

          if (records.isEmpty) {
            return const Center(child: Text('No medical records yet.'));
          }

          return ListView.builder(
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];

              return ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(record.title),
                subtitle: Text(record.category),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _showRecordDetails(record);
                },
              );
            },
          );
        },
      ),
    );
  }
}

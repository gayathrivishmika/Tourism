import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/checklist_item.dart';
import '../models/trip.dart';
import '../providers/tour_provider.dart';

// Checklist screen for items needed for a selected trip or tour package
class ChecklistScreen extends StatefulWidget {
  final Trip trip;

  const ChecklistScreen({super.key, required this.trip});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final TextEditingController itemController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      Provider.of<TourProvider>(context, listen: false)
          .loadChecklist(widget.trip.id);
    });
  }

  @override
  void dispose() {
    itemController.dispose();
    super.dispose();
  }

  void addItem() async {
    String text = itemController.text.trim();
    if (text.isEmpty) return;

    final tourProvider = Provider.of<TourProvider>(context, listen: false);
    await tourProvider.addChecklistItem(widget.trip.id, text);
    if (!mounted) return;
    itemController.clear();
  }

  @override
  Widget build(BuildContext context) {
    TourProvider provider = Provider.of<TourProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Checklist: ${widget.trip.title}'),
        backgroundColor: const Color(0xFF00796B),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Add new checklist item box
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: itemController,
                    decoration: const InputDecoration(
                      hintText: 'Add packing item (e.g. Camera, Raincoat)...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00796B),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  ),
                  onPressed: addItem,
                  child: const Text('Add'),
                ),
              ],
            ),
          ),

          // Checklist items list
          Expanded(
            child: provider.checklistItems.isEmpty
                ? const Center(child: Text('No checklist items yet.'))
                : ListView.builder(
                    itemCount: provider.checklistItems.length,
                    itemBuilder: (context, index) {
                      ChecklistItem item = provider.checklistItems[index];
                      bool done = item.isCompleted == 1;

                      return ListTile(
                        leading: Checkbox(
                          value: done,
                          activeColor: const Color(0xFF00796B),
                          onChanged: (_) =>
                              provider.toggleChecklistItem(item),
                        ),
                        title: Text(
                          item.title,
                          style: TextStyle(
                            decoration:
                                done ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => provider.deleteChecklistItem(item),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

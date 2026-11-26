import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:flutter/material.dart';

typedef LoadExercisePage = Future<List<CatalogExerciseSummary>?> Function(String query, int offset, int limit);

Future<String?> showWorkoutExercisePicker(BuildContext context, LoadExercisePage load) =>
    showUiKitModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      waitForDismissal: true,
      builder: (context) => WorkoutExercisePicker(load: load, onSelected: (id) => Navigator.of(context).pop(id)),
    );

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class WorkoutExercisePicker extends StatefulWidget {
  const WorkoutExercisePicker({super.key, required this.load, required this.onSelected});
  final LoadExercisePage load;
  final ValueChanged<String> onSelected;
  @override
  State<WorkoutExercisePicker> createState() => _WorkoutExercisePickerState();
}

class _WorkoutExercisePickerState extends State<WorkoutExercisePicker> {
  static const _pageSize = 50;
  String _query = '';
  int _offset = 0;
  late Future<List<CatalogExerciseSummary>?> _page;

  @override
  void initState() {
    super.initState();
    _page = widget.load('', 0, _pageSize);
  }

  void _load(String query, int offset) => setState(() {
    _query = query;
    _offset = offset;
    _page = widget.load(query, offset, _pageSize);
  });

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.only(left: 16, right: 16, bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .56,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add exercise', style: Theme.of(context).textTheme.titleLarge),
            TextField(
              decoration: const InputDecoration(hintText: 'Search exercises'),
              textInputAction: TextInputAction.search,
              onSubmitted: (value) => _load(value.trim(), 0),
            ),
            Expanded(
              child: FutureBuilder<List<CatalogExerciseSummary>?>(
                future: _page,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = snapshot.data;
                  if (items == null) {
                    return Center(
                      child: TextButton(onPressed: () => _load(_query, _offset), child: const Text('Retry')),
                    );
                  }
                  return Column(
                    children: [
                      Expanded(
                        child: items.isEmpty
                            ? const Center(child: Text('No exercises found'))
                            : ListView.builder(
                                key: ValueKey((_query, _offset)),
                                itemCount: items.length,
                                itemBuilder: (_, i) =>
                                    ListTile(title: Text(items[i].name), onTap: () => widget.onSelected(items[i].id)),
                              ),
                      ),
                      if (_offset > 0 || items.length == _pageSize)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: _offset > 0 ? () => _load(_query, _offset - _pageSize) : null,
                              child: const Text('Previous'),
                            ),
                            TextButton(
                              onPressed: items.length == _pageSize ? () => _load(_query, _offset + _pageSize) : null,
                              child: const Text('Next'),
                            ),
                          ],
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

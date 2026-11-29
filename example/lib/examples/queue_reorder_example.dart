import 'package:material_ui/material_ui.dart' hide DismissDirection;
import 'package:nib_components/nib_components.dart';
import 'package:nib_motion/nib_motion.dart';

class QueueReorderExample extends StatelessWidget {
  const QueueReorderExample({super.key});

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: () => showNibBottomSheet<void>(
      context,
      title: 'Up next',
      animated: true,
      snapPoints: const [0.5, 0.9],
      content: const _Queue(),
    ),
    icon: const Icon(Icons.queue_music),
    label: const Text('Open test queue'),
  );
}

class _Queue extends StatefulWidget {
  const _Queue();

  @override
  State<_Queue> createState() => _QueueState();
}

class _QueueState extends State<_Queue> {
  static const _rowHeight = 60.0;
  final _tracks = ['Motion Study', 'Quiet Signal', 'Afterglow', 'Night Drive'];

  @override
  Widget build(BuildContext context) => NibPresence(
    exitLayout: NibExitLayout.pop,
    layoutBuilder: (context, children) => ReorderableListView(
      buildDefaultDragHandles: false,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      onReorderItem: (from, to) => setState(() {
        _tracks.insert(to, _tracks.removeAt(from));
      }),
      children: children,
    ),
    children: [
      for (final (index, title) in _tracks.indexed)
        NibMotion(
          key: ValueKey(title),
          initial: const NibAnim(opacity: 0, y: 12),
          animate: const NibAnim(opacity: 1, y: 0),
          exit: const NibAnim(opacity: 0, x: 80),
          transition: NibTransition.springSnappy,
          child: NibSwipeDismiss(
            dismissDirection: DismissDirection.endToStart,
            dismissThreshold: 0.4,
            onDismissed: () => setState(() => _tracks.remove(title)),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              color: Theme.of(context).colorScheme.errorContainer,
              child: const Icon(Icons.delete_outline_rounded),
            ),
            child: SizedBox(
              height: _rowHeight,
              child: Row(
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: SizedBox(
                      key: ValueKey('handle-$title'),
                      width: 48,
                      height: _rowHeight,
                      child: const Icon(Icons.drag_handle_rounded),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove $title',
                    onPressed: () => setState(() => _tracks.remove(title)),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

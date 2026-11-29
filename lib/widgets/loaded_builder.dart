import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../services/public_documents.dart';

class LoadedBuilder<T> extends StatefulWidget {
  final Stream<Loaded<T>> Function() watch;
  final Duration patience;
  final T? initial;
  final Widget Function(BuildContext context, Loaded<T> state) builder;

  const LoadedBuilder({
    required this.watch,
    required this.builder,
    this.patience = const Duration(seconds: 30),
    this.initial,
    super.key,
  });

  @override
  State<LoadedBuilder<T>> createState() => _LoadedBuilderState<T>();
}

class _LoadedBuilderState<T> extends State<LoadedBuilder<T>> {
  late Loaded<T> _state = switch (widget.initial) {
    final value? => (status: LoadStatus.ready, value: value),
    null => loadingDocument,
  };
  StreamSubscription<Loaded<T>>? _subscription;
  Timer? _giveUp;

  @override
  void initState() {
    super.initState();
    _subscription = widget.watch().listen(_update);
    _giveUp = Timer(widget.patience, () {
      if (_state.status == LoadStatus.loading) _update(unavailableDocument);
    });
  }

  void _update(Loaded<T> state) {
    if (state.status != LoadStatus.loading) _giveUp?.cancel();
    if (mounted) setState(() => _state = state);
  }

  @override
  void dispose() {
    _giveUp?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _state);
}

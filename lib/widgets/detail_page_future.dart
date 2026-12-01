import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'skeleton.dart';

typedef DetailContentBuilder =
    Widget Function(Map<String, dynamic> details, Map<String, dynamic>? images);

class DetailPageFuture extends StatelessWidget {
  final Future<List<Map<String, dynamic>?>>? future;
  final DetailContentBuilder builder;

  const DetailPageFuture({
    required this.future,
    required this.builder,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>?>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Skeletonizer(child: builder(placeholderDetails, null));
        }
        final details = snapshot.data?.first;
        if (snapshot.hasError || details == null) {
          return const Center(child: Text('Error loading details'));
        }
        return builder(details, snapshot.data![1]);
      },
    );
  }
}

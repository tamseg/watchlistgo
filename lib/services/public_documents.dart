import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/episode.dart';
import '../models/series_info.dart';

enum LoadStatus { loading, ready, unavailable }

typedef Loaded<T> = ({LoadStatus status, T? value});

const loadingDocument = (status: LoadStatus.loading, value: null);
const unavailableDocument = (status: LoadStatus.unavailable, value: null);

class PublicDocuments {
  final FirebaseFirestore _firestore;

  PublicDocuments({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<Loaded<SeriesInfo>> seriesInfo(int tmdbId) =>
      _watch('seriesInfo/$tmdbId', SeriesInfo.fromJson);

  Future<Loaded<SeriesInfo>> seriesInfoFromServer(int tmdbId) async {
    try {
      final snap = await _firestore
          .doc('seriesInfo/$tmdbId')
          .get(const GetOptions(source: Source.server));
      if (!snap.exists) return unavailableDocument;
      return (
        status: LoadStatus.ready,
        value: SeriesInfo.fromJson(snap.data()!),
      );
    } catch (_) {
      return unavailableDocument;
    }
  }

  Stream<Loaded<SeriesEpisodes>> seriesEpisodes(int tmdbId) =>
      _watch('seriesEpisodes/$tmdbId', SeriesEpisodes.fromJson);

  Stream<Loaded<T>> _watch<T>(
    String path,
    T Function(Map<String, dynamic> json) fromJson,
  ) => _firestore
      .doc(path)
      .snapshots()
      .map<Loaded<T>>(
        (snap) => snap.exists
            ? (status: LoadStatus.ready, value: fromJson(snap.data()!))
            : loadingDocument,
      )
      .transform(
        StreamTransformer.fromHandlers(
          handleError: (error, stackTrace, sink) =>
              sink.add(unavailableDocument),
        ),
      );
}

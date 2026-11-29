import 'dart:async';
import 'dart:collection';
import 'package:flutter/foundation.dart';
import '../models/episode.dart';
import '../models/episode_progress.dart';
import '../models/personal_status.dart';
import '../models/series_info.dart';
import 'public_documents.dart';
import 'watchlist_repository.dart';

class SeriesStatusTracker extends ChangeNotifier {
  final WatchlistRepository _repository;
  final Stream<Loaded<SeriesInfo>> Function(int id) _watchInfo;
  final Stream<Loaded<SeriesEpisodes>> Function(int id) _watchEpisodes;
  final DateTime Function() _now;

  final _subscriptions = <int, List<StreamSubscription<Object?>>>{};
  final _info = <int, SeriesInfo>{};
  final _episodes = <int, SeriesEpisodes>{};
  final _statuses = <int, PersonalStatus>{};
  late final StreamSubscription<List<int>> _followed;

  SeriesStatusTracker({
    required WatchlistRepository repository,
    Stream<Loaded<SeriesInfo>> Function(int id)? watchInfo,
    Stream<Loaded<SeriesEpisodes>> Function(int id)? watchEpisodes,
    DateTime Function()? now,
  }) : _repository = repository,
       _watchInfo = watchInfo ?? PublicDocuments().seriesInfo,
       _watchEpisodes = watchEpisodes ?? PublicDocuments().seriesEpisodes,
       _now = now ?? DateTime.now {
    track(repository.currentSeriesIds);
    _followed = repository.seriesStream.listen(track);
  }

  Map<int, PersonalStatus> get statuses => UnmodifiableMapView(_statuses);

  SeriesInfo? infoOf(int id) => _info[id];

  bool get _allKnown => _statuses.length >= _subscriptions.length;

  Future<void> get allKnown {
    if (_allKnown) return Future.value();
    final done = Completer<void>();
    void check() {
      if (!_allKnown) return;
      removeListener(check);
      done.complete();
    }

    addListener(check);
    return done.future;
  }

  void track(Iterable<int> ids) {
    final wanted = ids.toSet();
    var changed = false;
    for (final id in _subscriptions.keys.toList()) {
      if (wanted.contains(id)) continue;
      _untrack(id);
      changed = true;
    }
    for (final id in wanted.where((id) => !_subscriptions.containsKey(id))) {
      _subscriptions[id] = [
        _watchInfo(id).listen((state) {
          final info = state.value;
          if (info == null) return;
          _info[id] = info;
          _update(id);
        }),
        _watchEpisodes(id).listen((state) {
          final episodes = state.value;
          if (episodes == null) return;
          _episodes[id] = episodes;
          _update(id);
        }),
        _repository.watchedStream(id).listen((_) => _update(id)),
      ];
    }
    if (changed) notifyListeners();
  }

  void _untrack(int id) {
    for (final subscription in _subscriptions.remove(id)!) {
      subscription.cancel();
    }
    _info.remove(id);
    _episodes.remove(id);
    _statuses.remove(id);
  }

  void _update(int id) {
    final info = _info[id];
    final episodes = _episodes[id];
    if (info == null || episodes == null) return;
    final progress = EpisodeProgress(
      episodes.episodes,
      _repository.watchedEpisodes(id),
      _now(),
    );
    final status = personalStatus(
      progress,
      info.state,
      dropped: _repository.isDropped(id),
    );
    if (_statuses[id] == status) return;
    _statuses[id] = status;
    notifyListeners();
  }

  @override
  void dispose() {
    _followed.cancel();
    for (final id in _subscriptions.keys.toList()) {
      _untrack(id);
    }
    super.dispose();
  }
}

const { tmdb } = require('./tv/providers');
const { followerFids, pushAndLog } = require('./tv/push');
const { isoDay } = require('./tv/time');

const onWatchlist = data => data.status === 'watchlist';

async function watchlistMovieIds(db) {
  const snap = await db
    .collectionGroup('movies')
    .where('removed', '==', false)
    .get();
  const ids = snap.docs
    .filter(d => onWatchlist(d.data()))
    .map(d => Number(d.get('tmdbId') ?? d.id));
  return [...new Set(ids)];
}

async function notifyMovieReleases({
  db,
  now = new Date(),
  log = console.log,
}) {
  const today = isoDay(now);
  const ids = await watchlistMovieIds(db);
  for (const id of ids) {
    try {
      const stateRef = db.doc(`notificationState/movie_${id}`);
      const state = (await stateRef.get()).data();
      if (state?.notifiedRelease) continue;
      const movie = await tmdb(`/movie/${id}`);
      if (movie?.release_date !== today) continue;

      const fids = await followerFids(db, 'movies', id, onWatchlist);
      await pushAndLog({
        db,
        fids,
        title: `🎬 ${movie.title}`,
        body: 'Now in theaters!',
        type: 'movie',
        id,
        imagePath: movie.backdrop_path,
        label: movie.title,
        logBody: 'released',
        log,
      });
      await stateRef.set({ notifiedRelease: true }, { merge: true });
    } catch (e) {
      log(`Failed to check movie ${id}: ${e.message}`);
    }
  }
  log(`Checked ${ids.length} watchlist movies.`);
}

module.exports = { notifyMovieReleases };

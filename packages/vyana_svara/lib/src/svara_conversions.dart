import 'svara_models.dart';

/// Turns the ring's wall clock ([SvaraSample.deviceLocalSeconds]) into Unix
/// seconds, using this phone's time zone. The ring's day is then always the
/// phone's day, also across a daylight saving change.
int svaraEpochSeconds(int deviceLocalSeconds) {
  final wall = DateTime.fromMillisecondsSinceEpoch(deviceLocalSeconds * 1000,
      isUtc: true);
  return DateTime(wall.year, wall.month, wall.day, wall.hour, wall.minute,
              wall.second)
          .millisecondsSinceEpoch ~/
      1000;
}

/// RMSSD in milliseconds, or 0 when the record has none.
///
/// The ring sends half the value and both native packages pass that byte on,
/// so it is doubled here and nowhere else.
int svaraHrvMillis(int rawHrv) => rawHrv <= 0 ? 0 : rawHrv * 2;

/// The ring's own stress index, 1 to 100 and not rescaled, or null when the
/// record has none.
int? svaraStress(int rawStress) =>
    rawStress >= 1 && rawStress <= 100 ? rawStress : null;

/// The amounts walked in one interval.
class SvaraSteps {
  const SvaraSteps({
    required this.start,
    required this.end,
    required this.steps,
    required this.distance,
    required this.calories,
  });

  /// Unix seconds.
  final int start;
  final int end;
  final int steps;
  final int distance;
  final int calories;
}

const int _daySeconds = 86400;

/// The ring writes one record per five minutes.
const int svaraSlotSeconds = 300;

/// Sorts records by the ring's clock and keeps one per moment. A later copy of
/// the same record wins: its running totals are the newer ones.
List<SvaraSample> svaraSorted(Iterable<SvaraSample> samples) {
  final byTime = <int, SvaraSample>{};
  for (final sample in samples) {
    if (sample.deviceLocalSeconds > 0) {
      byTime[sample.deviceLocalSeconds] = sample;
    }
  }
  return byTime.values.toList()
    ..sort((a, b) => a.deviceLocalSeconds.compareTo(b.deviceLocalSeconds));
}

/// Turns the ring's running totals into amounts per record, so that adding up
/// a day's records gives the ring's own total for that day.
///
/// The first record of a day keeps its full value. When a total drops within a
/// day the amount is zero, and counting goes on only past the highest total
/// already seen, so nothing is counted twice. Later records in which nothing
/// moved are left out.
List<SvaraSteps> svaraStepRecords(Iterable<SvaraSample> samples) {
  final records = <SvaraSteps>[];
  int? day;
  var steps = 0, distance = 0, calories = 0;
  for (final sample in svaraSorted(samples)) {
    final sampleDay = sample.deviceLocalSeconds ~/ _daySeconds;
    final isFirst = sampleDay != day;
    if (isFirst) {
      day = sampleDay;
      steps = distance = calories = 0;
    }
    int gain(int total, int highest) => total > highest ? total - highest : 0;
    final record = SvaraSteps(
      start: svaraEpochSeconds(sample.deviceLocalSeconds),
      end: svaraEpochSeconds(sample.deviceLocalSeconds) + svaraSlotSeconds,
      steps: gain(sample.steps, steps),
      distance: gain(sample.distance, distance),
      calories: gain(sample.calories, calories),
    );
    steps += record.steps;
    distance += record.distance;
    calories += record.calories;
    if (isFirst ||
        record.steps > 0 ||
        record.distance > 0 ||
        record.calories > 0) {
      records.add(record);
    }
  }
  return records;
}

enum SvaraSleepStage { unknown, awake, rem, light, deep }

class SvaraSleepSegment {
  const SvaraSleepSegment(this.stage, this.start, this.duration);
  final SvaraSleepStage stage;

  /// Unix seconds.
  final int start;
  final int duration;
}

class SvaraSleepSession {
  const SvaraSleepSession(this.segments);
  final List<SvaraSleepSegment> segments;

  int get start => segments.first.start;
  int get end => segments.last.start + segments.last.duration;

  int secondsOf(SvaraSleepStage stage) => segments
      .where((segment) => segment.stage == stage)
      .fold(0, (sum, segment) => sum + segment.duration);
}

/// The longest stretch without a sleep stage that stays inside one session.
/// The app joins sessions into a night with the same limit.
const int svaraSleepGapSeconds = 90 * 60;

/// Records further apart than this have at least one missing between them.
const int _missingRecordSeconds = svaraSlotSeconds * 3 ~/ 2;

/// Builds sleep sessions from the stage in each record.
///
/// A session starts and ends with sleep (REM, light or deep): being awake or
/// unknown before and after it is not sleep. Awake and unknown records between
/// two sleep records stay in the session as what they are; unknown is never
/// turned into a stage. Missing records, and more than [svaraSleepGapSeconds]
/// without sleep, end the session.
///
/// [historyStart] is the midnight, on the ring's clock, at which the history
/// that was read begins. A night already under way then is only partly known,
/// so sleep that starts within [svaraSleepGapSeconds] of it is left out.
List<SvaraSleepSession> svaraSleepSessions(Iterable<SvaraSample> samples,
    {int? historyStart}) {
  final sorted =
      svaraSorted(samples.where((sample) => sample.sleepStage != null));
  final sessions = <SvaraSleepSession>[];
  // Records of the open session, and awake/unknown ones that join it only if
  // sleep follows.
  var open = <_Slot>[];
  var pending = <_Slot>[];

  void close() {
    final isCut = open.isNotEmpty &&
        historyStart != null &&
        open.first.at < historyStart + svaraSleepGapSeconds;
    if (open.isNotEmpty && !isCut) {
      sessions.add(SvaraSleepSession(_segments(open)));
    }
    open = [];
    pending = [];
  }

  var previousLength = svaraSlotSeconds;
  for (var i = 0; i < sorted.length; i++) {
    final at = sorted[i].deviceLocalSeconds;
    final toNext =
        i + 1 < sorted.length ? sorted[i + 1].deviceLocalSeconds - at : null;
    final isFollowed = toNext != null && toNext <= _missingRecordSeconds;
    final length = isFollowed ? toNext : previousLength;
    previousLength = length;

    final slot = _Slot(_stageOf(sorted[i].sleepStage), at, length);
    final isSleep = slot.stage.index >= SvaraSleepStage.rem.index;
    if (isSleep) {
      if (open.isNotEmpty && at - open.last.end > svaraSleepGapSeconds) {
        close();
      }
      open.addAll(pending);
      pending = [];
      open.add(slot);
    } else if (open.isNotEmpty) {
      pending.add(slot);
    }
    if (!isFollowed) close();
  }
  return sessions;
}

SvaraSleepStage _stageOf(int? raw) => raw != null && raw > 0 && raw < 5
    ? SvaraSleepStage.values[raw]
    : SvaraSleepStage.unknown;

List<SvaraSleepSegment> _segments(List<_Slot> slots) {
  final segments = <SvaraSleepSegment>[];
  var from = 0;
  for (var i = 1; i <= slots.length; i++) {
    if (i < slots.length && slots[i].stage == slots[from].stage) continue;
    final seconds =
        slots.getRange(from, i).fold<int>(0, (sum, slot) => sum + slot.length);
    segments.add(SvaraSleepSegment(
        slots[from].stage, svaraEpochSeconds(slots[from].at), seconds));
    from = i;
  }
  return segments;
}

class _Slot {
  const _Slot(this.stage, this.at, this.length);
  final SvaraSleepStage stage;

  /// The ring's clock.
  final int at;
  final int length;

  int get end => at + length;
}

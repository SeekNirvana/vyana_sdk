import 'package:flutter_test/flutter_test.dart';
import 'package:vyana_svara/vyana_svara.dart';

/// The ring's clock for a moment, as it is sent.
int ringTime(int day, int hour, int minute) =>
    DateTime.utc(2026, 7, day, hour, minute).millisecondsSinceEpoch ~/ 1000;

int unix(int day, int hour, int minute) =>
    DateTime(2026, 7, day, hour, minute).millisecondsSinceEpoch ~/ 1000;

SvaraSample steps(int day, int hour, int minute, int steps,
        {int distance = 0, int calories = 0}) =>
    SvaraSample(
        deviceLocalSeconds: ringTime(day, hour, minute),
        steps: steps,
        distance: distance,
        calories: calories);

/// One record every five minutes from the given time, one per stage.
List<SvaraSample> night(int day, int hour, int minute, List<int> stages) => [
      for (var i = 0; i < stages.length; i++)
        SvaraSample(
            deviceLocalSeconds: ringTime(day, hour, minute) + i * 300,
            sleepStage: stages[i])
    ];

void main() {
  int total(Iterable<SvaraSteps> records) =>
      records.fold(0, (sum, record) => sum + record.steps);

  test('the ring clock is read as phone-local time', () {
    expect(svaraEpochSeconds(ringTime(10, 0, 5)), unix(10, 0, 5));
  });

  test('HRV is doubled once, and none stays none', () {
    expect(svaraHrvMillis(21), 42);
    expect(svaraHrvMillis(0), 0);
  });

  test('stress is passed on as it is, and only from 1 to 100', () {
    expect([for (final raw in [-1, 0, 1, 42, 100, 101, 255]) svaraStress(raw)],
        [null, null, 1, 42, 100, null, null]);
  });

  group('steps', () {
    test('become amounts that add up to the running total', () {
      final records = svaraStepRecords([
        steps(10, 8, 0, 100, distance: 70, calories: 4),
        steps(10, 8, 5, 100, distance: 70, calories: 4),
        steps(10, 8, 10, 350, distance: 240, calories: 13),
      ]);
      expect([for (final r in records) r.steps], [100, 250]);
      expect([for (final r in records) r.distance], [70, 170]);
      expect([for (final r in records) r.calories], [4, 9]);
      expect(records.first.start, unix(10, 8, 0));
      expect(records.first.end, unix(10, 8, 5));
    });

    test('start again at midnight, keeping the first record of the day', () {
      final records = svaraStepRecords([
        steps(10, 23, 50, 8000),
        steps(10, 23, 55, 8100),
        steps(11, 0, 0, 20),
        steps(11, 7, 0, 500),
      ]);
      expect([for (final r in records) r.steps], [8000, 100, 20, 480]);
      expect(total(records.skip(2)), 500);
    });

    test('a first record of zero is kept', () {
      final records = svaraStepRecords([steps(10, 0, 0, 0)]);
      expect(records.single.steps, 0);
    });

    test('a counter that drops during the day adds nothing twice', () {
      final records = svaraStepRecords([
        steps(10, 9, 0, 1000),
        steps(10, 9, 5, 0), // a health-only record, or a restart
        steps(10, 9, 10, 1000),
        steps(10, 9, 15, 1200),
      ]);
      expect(records.every((r) => r.steps >= 0), isTrue);
      expect(total(records), 1200);
    });

    test('are the same for doubled and unsorted records', () {
      final samples = [steps(10, 9, 0, 10), steps(10, 9, 5, 30)];
      final records = svaraStepRecords([...samples.reversed, ...samples]);
      expect([for (final r in records) r.steps], [10, 20]);
    });
  });

  group('sleep', () {
    test('joins equal stages and drops the edges', () {
      final session =
          svaraSleepSessions(night(10, 23, 0, [0, 1, 3, 3, 4, 2, 1, 0])).single;
      expect([
        for (final s in session.segments) (s.stage, s.duration)
      ], [
        (SvaraSleepStage.light, 600),
        (SvaraSleepStage.deep, 300),
        (SvaraSleepStage.rem, 300),
      ]);
      expect(session.start, unix(10, 23, 10));
      expect(session.end, unix(10, 23, 30));
    });

    test('keeps unknown as unknown inside a night', () {
      final session =
          svaraSleepSessions(night(10, 23, 0, [3, 0, 9, 1, 4])).single;
      expect([
        for (final s in session.segments) (s.stage, s.duration)
      ], [
        (SvaraSleepStage.light, 300),
        (SvaraSleepStage.unknown, 600),
        (SvaraSleepStage.awake, 300),
        (SvaraSleepStage.deep, 300),
      ]);
      expect(session.secondsOf(SvaraSleepStage.unknown), 600);
    });

    test('a day without stages has no sleep', () {
      expect(svaraSleepSessions(night(10, 9, 0, [0, 0, 1, 1, 0])), isEmpty);
    });

    test('goes on across midnight', () {
      final session =
          svaraSleepSessions(night(10, 23, 50, [3, 3, 3, 3])).single;
      expect(session.end - session.start, 1200);
    });

    test('missing records and long waking end a session', () {
      expect(
          svaraSleepSessions([
            ...night(10, 23, 0, [3, 3]),
            ...night(11, 1, 0, [3, 3])
          ]),
          hasLength(2));
      expect(
          svaraSleepSessions(night(10, 13, 0, [3, ...List.filled(20, 1), 3])),
          hasLength(2));
    });

    test('records of another kind do not cut or change a night', () {
      final sessions = svaraSleepSessions([
        ...night(10, 23, 0, [3, 3, 4, 4]),
        steps(10, 23, 7, 4000),
        steps(10, 23, 30, 4000),
      ]);
      expect([
        for (final s in sessions.single.segments) (s.stage, s.duration)
      ], [
        (SvaraSleepStage.light, 600),
        (SvaraSleepStage.deep, 600),
      ]);
    });

    test('a night cut by the start of the history is left out', () {
      final samples = [
        ...night(4, 0, 0, [3, 3, 3]),
        ...night(4, 23, 0, [3, 3, 3]),
      ];
      final sessions =
          svaraSleepSessions(samples, historyStart: ringTime(4, 0, 0));
      expect(sessions.single.start, unix(4, 23, 0));
    });
  });

  group('events', () {
    test('a reading carries the time the ring took it', () {
      final event = svaraEvent({
        'type': 'reading',
        'kind': 'heartRate',
        'value': 61,
        't': ringTime(10, 8, 0),
      }) as SvaraReadingEvent;
      expect(event.value, 61);
      expect(event.takenAt, DateTime(2026, 7, 10, 8));
    });

    test('zero is not a reading', () {
      expect(
          svaraEvent({'type': 'reading', 'kind': 'stress', 'value': 0}), null);
    });

    test('error names are the same from both platforms', () {
      expect(svaraException('NO_RECORDING_FILE', '', false).code,
          'noRecordingFile');
      expect(
          svaraException('noRecordingFile', '', false).code, 'noRecordingFile');
      expect(svaraException('BUSY', '', true).code, 'busy');
    });

    test('a saved hold arrives with its file', () {
      final event = svaraEvent({
        'type': 'voice',
        'phase': 'completed',
        'session': 'a',
        'destination': 'assistant',
        'file': {'path': '/x.wav', 'millis': 1500, 't': ringTime(10, 8, 0)},
      }) as SvaraVoiceEvent;
      expect(event.destination, SvaraVoiceDestination.assistant);
      expect(event.file!.duration, const Duration(milliseconds: 1500));
      expect(event.file!.deletedFromRing, isFalse);
    });

    test('an event this version does not know is skipped', () {
      expect(svaraEvent({'type': 'something new'}), isNull);
    });
  });
}

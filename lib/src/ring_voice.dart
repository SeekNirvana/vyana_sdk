import 'package:vyana_svara/vyana_svara.dart';

/// Voice on a ring with a microphone: hold-to-talk, and recordings the ring
/// made by itself. Get it from `RingManager.voice`.
///
/// Audio is saved as WAV: 16 kHz, mono, 16-bit. It stays on the phone; this SDK
/// sends it nowhere. Calls throw [SvaraException] when they fail.
class RingVoice {
  RingVoice(this._ring);

  final SvaraRing _ring;

  /// Accepts holds of the ring's button from now on, until [disarmHoldToTalk]
  /// or a disconnect-and-unpair. Call it as soon as the ring is connected and
  /// again whenever the destination changes: the ring gives up after 350 ms, so
  /// the choice cannot wait for the press.
  ///
  /// Each hold saves a WAV file in [directory], an existing or new folder of
  /// the app. With [streamAudio] the audio also arrives in [events] while the
  /// user speaks.
  Future<void> armHoldToTalk(SvaraVoiceDestination destination,
          {required String directory, bool streamAudio = false}) =>
      _ring.armHoldToTalk(destination,
          directory: directory, streamAudio: streamAudio);

  /// Ignores holds from now on. A hold in progress is still completed.
  Future<void> disarmHoldToTalk() => _ring.disarmHoldToTalk();

  /// Hold-to-talk events, in order: pressed, started, audio, released,
  /// completed or failed. Only `completed` means the file is saved.
  Stream<SvaraVoiceEvent> get events =>
      _ring.events.where((event) => event is SvaraVoiceEvent).cast();

  /// Tells the ring that the app has finished with the last hold.
  Future<void> handled(SvaraVoiceDestination destination) =>
      _ring.voiceHandled(destination);

  /// How many recordings the ring holds. It does not list them.
  Future<SvaraRecordings> recordings() => _ring.recordings();

  /// The number of recordings, each time the ring reports a change.
  Stream<int> get recordingCount => _ring.events
      .where((event) => event is SvaraRecordingCountEvent)
      .map((event) => (event as SvaraRecordingCountEvent).count);

  /// Ends the recording the ring is making and keeps it, for example one that
  /// was started by accident. Returns false when the ring makes none.
  Future<bool> stopRecording() => _ring.stopRecording();

  /// Saves the oldest recording in [directory] as a WAV file. The ring gives
  /// out its oldest recording only; the next one becomes available after this
  /// one is deleted from the ring.
  ///
  /// The ring keeps its copy unless [deleteFromRing] is true. Then it is deleted
  /// after the file is completely saved, never before. Check
  /// [SvaraAudioFile.deletedFromRing]: if the ring did not confirm, its oldest
  /// recording is still this one.
  Future<SvaraAudioFile> downloadOldest(
          {required String directory, bool deleteFromRing = false}) =>
      _ring.downloadOldestRecording(
          directory: directory, deleteFromRing: deleteFromRing);

  /// Progress of [downloadOldest].
  Stream<SvaraDownloadProgressEvent> get downloadProgress =>
      _ring.events.where((event) => event is SvaraDownloadProgressEvent).cast();

  /// Deletes from the ring the recording that [saved] was made from.
  ///
  /// The ring can only delete a recording at the end of a transfer, so this
  /// takes as long as downloading it again. Returns false, and deletes nothing,
  /// when the ring's oldest recording is a different one.
  Future<bool> deleteFromRing(SvaraAudioFile saved) =>
      _ring.deleteOldestRecording(saved);

  Future<void> cancelDownload() => _ring.cancelDownload();
}

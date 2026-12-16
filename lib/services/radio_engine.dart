import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/stations.dart';
import 'sound_fx.dart';

enum RadioStatus { standby, connecting, playing, error }

/// Core singleton engine driving the radio: power, tuning, the multi-URL
/// fallback chain, volume, sleep timer and persistence of edited URLs.
class RadioEngine extends ChangeNotifier {
  RadioEngine._();
  static final RadioEngine instance = RadioEngine._();

  late final AudioPlayer _player;
  RadioAudioHandler? _handler;
  bool _serviceReady = false;

  bool isOn = false;
  int stationIndex = 0;
  RadioStatus status = RadioStatus.standby;
  String statusText = 'STANDBY';

  double volume = 65;

  /// Index of the URL currently used inside the active station chain.
  int activeUrlIndex = 0;

  Timer? _sleepTicker;
  int _sleepSeconds = 0;

  /// Edited station URL chains persisted in shared_preferences, keyed by
  /// station name.
  Map<String, List<String>> urlOverrides = {};

  bool get isPlaying => status == RadioStatus.playing;
  bool get isBusy => status == RadioStatus.connecting;
  Station get station => kStations[stationIndex];
  int get sleepSeconds => _sleepSeconds;
  bool get sleepActive => _sleepSeconds > 0;

  /// Effective URL chain for a station (override if the user edited it).
  List<String> urlsFor(int index) {
    final st = kStations[index];
    return urlOverrides[st.name] ?? st.urls;
  }

  Future<void> init() async {
    _player = AudioPlayer();
    await SoundFx.instance.init();
    await _loadPrefs();
    _player.playbackEventStream.listen(
      (_) {},
      onError: (Object e, StackTrace st) => _onStreamError(e),
    );
  }

  Future<void> _ensureAudioService() async {
    if (_serviceReady) return;
    _handler = await AudioService.init(
      builder: () => RadioAudioHandler(this),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'ir.vintageradio.vintage_radio.playback',
        androidNotificationChannelName: 'Vintage Radio Playback',
        androidNotificationChannelDescription: 'Live internet radio streaming',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    );
    _serviceReady = true;
  }

  // ----------------------------------------------------------------- power

  Future<void> powerOn() async {
    if (isOn) return;
    await _ensureAudioService();
    isOn = true;
    SoundFx.instance.playClick();
    await tune(stationIndex);
  }

  Future<void> powerOff() async {
    if (!isOn && status == RadioStatus.standby) return;
    isOn = false;
    _stopSleepTicker();
    _sleepSeconds = 0;
    try {
      await _player.stop();
    } catch (_) {}
    status = RadioStatus.standby;
    statusText = 'STANDBY';
    notifyListeners();
  }

  // --------------------------------------------------------------- tuning

  Future<void> tune(int index) async {
    if (!isOn) return;
    if (index < 0 || index >= kStations.length) return;
    stationIndex = index;
    status = RadioStatus.connecting;
    statusText = 'CONNECTING…';
    notifyListeners();
    SoundFx.instance.playTuning();

    var chain = List<String>.from(urlsFor(index));

    for (int i = 0; i < chain.length; i++) {
      final ok = await _tryPlay(chain[i], i);
      if (ok) return;
    }

    // All static URLs failed — look the station up on radio-browser.info.
    status = RadioStatus.connecting;
    statusText = 'CONNECTING…';
    notifyListeners();
    final dynamicUrls = await _fetchRadioBrowserUrls(station.radioBrowserQuery);
    chain = dynamicUrls.where((u) => !chain.contains(u)).toList();
    for (int i = 0; i < chain.length; i++) {
      final ok = await _tryPlay(chain[i], i);
      if (ok) return;
    }

    status = RadioStatus.error;
    statusText = 'NO SIGNAL';
    notifyListeners();
  }

  Future<bool> _tryPlay(String url, int urlIndex) async {
    try {
      activeUrlIndex = urlIndex;
      await _player.setAudioSource(AudioSource.uri(Uri.parse(url)));
      await _player.setVolume(volume / 100);
      await _player.play();
      status = RadioStatus.playing;
      statusText = 'LIVE';
      _publishMediaState(url);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('URL failed ($url): $e');
      return false;
    }
  }

  Future<void> resumePlayback() async {
    if (!isOn) {
      await powerOn();
      return;
    }
    try {
      await _player.play();
    } catch (_) {
      await tune(stationIndex);
    }
  }

  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (_) {}
  }

  Future<void> testUrl(String url) async {
    if (!isOn) {
      await _ensureAudioService();
      isOn = true;
      notifyListeners();
    }
    final ok = await _tryPlay(url, 0);
    if (!ok) {
      status = RadioStatus.error;
      statusText = 'NO SIGNAL';
      notifyListeners();
    }
  }

  void _onStreamError(Object e) {
    if (!isOn) return;
    if (status == RadioStatus.playing) {
      final chain = List<String>.from(urlsFor(stationIndex));
      final next = activeUrlIndex + 1;
      if (next < chain.length) {
        _tryPlay(chain[next], next);
      } else {
        status = RadioStatus.error;
        statusText = 'NO SIGNAL';
        notifyListeners();
      }
    }
  }

  /// Fetch live station URLs from the radio-browser.info directory.
  Future<List<String>> _fetchRadioBrowserUrls(String? query) async {
    if (query == null) return [];
    try {
      final uri = Uri.parse(
        '$kRadioBrowserApi/json/stations/byname/${Uri.encodeComponent(query)}'
        '?limit=5&order=votes&reverse=true&hidebroken=true',
      );
      final request = await HttpClient().getUrl(uri);
      request.headers.set('User-Agent', 'VintageRadio/1.0');
      final response = await request.close();
      if (response.statusCode != 200) return [];
      final body = await response.transform(utf8.decoder).join();
      final list = jsonDecode(body) as List<dynamic>;
      return list
          .map((e) => (e['url'] ?? '') as String)
          .where((u) => u.startsWith('http'))
          .toList();
    } catch (e) {
      debugPrint('radio-browser lookup failed: $e');
      return [];
    }
  }

  // --------------------------------------------------------------- volume

  Future<void> setVolume(double v) async {
    volume = v.clamp(0, 100).toDouble();
    try {
      await _player.setVolume(volume / 100);
    } catch (_) {}
    notifyListeners();
    final sp = await SharedPreferences.getInstance();
    await sp.setInt('volume', volume.round());
  }

  Future<void> volumeStep(double delta) => setVolume(volume + delta);

  // ---------------------------------------------------------- sleep timer

  void addSleep(int minutes) {
    _sleepSeconds = ((_sleepSeconds + minutes * 60).clamp(0, 90 * 60)).toInt();
    _startSleepTicker();
    notifyListeners();
  }

  void clearSleep() {
    _sleepSeconds = 0;
    _stopSleepTicker();
    notifyListeners();
  }

  void _startSleepTicker() {
    _stopSleepTicker();
    if (_sleepSeconds <= 0) return;
    _sleepTicker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sleepSeconds <= 1) {
        _sleepSeconds = 0;
        timer.cancel();
        _sleepTicker = null;
        powerOff();
        return;
      }
      _sleepSeconds--;
      notifyListeners();
    });
  }

  void _stopSleepTicker() {
    _sleepTicker?.cancel();
    _sleepTicker = null;
  }

  // ------------------------------------------------------ persistence

  Future<void> _loadPrefs() async {
    final sp = await SharedPreferences.getInstance();
    volume = ((sp.getInt('volume') ?? 65).toDouble().clamp(0, 100)).toDouble();
    final raw = sp.getString('station_urls');
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        urlOverrides = decoded.map(
          (k, v) => MapEntry(k, (v as List).cast<String>()),
        );
      } catch (_) {
        urlOverrides = {};
      }
    }
  }

  Future<void> saveStationUrls(int index, List<String> urls) async {
    urlOverrides[kStations[index].name] = urls;
    final sp = await SharedPreferences.getInstance();
    await sp.setString('station_urls', jsonEncode(urlOverrides));
    notifyListeners();
  }

  Future<void> resetStationUrls(int index) async {
    urlOverrides.remove(kStations[index].name);
    final sp = await SharedPreferences.getInstance();
    await sp.setString('station_urls', jsonEncode(urlOverrides));
    notifyListeners();
  }

  // -------------------------------------------------- media notification

  void _publishMediaState(String url) {
    final handler = _handler;
    if (handler == null) return;
    handler.mediaItem.add(
      MediaItem(
        id: url,
        title: station.name,
        artist: '${station.frequencyLabel} MHz',
        album: 'Vintage Internet Radio',
      ),
    );
    handler.playbackState.add(
      PlaybackState(
        controls: const [MediaControl.pause, MediaControl.stop],
        systemActions: const {MediaAction.stop},
        processingState: AudioProcessingState.ready,
        playing: true,
      ),
    );
  }

  void publishPausedState() {
    final handler = _handler;
    if (handler == null) return;
    handler.playbackState.add(
      PlaybackState(
        controls: const [MediaControl.play, MediaControl.stop],
        systemActions: const {MediaAction.stop},
        processingState: AudioProcessingState.ready,
        playing: false,
      ),
    );
  }
}

/// audio_service handler bridging lock-screen/notification controls to the
/// engine.
class RadioAudioHandler extends BaseAudioHandler {
  RadioAudioHandler(this.engine);

  final RadioEngine engine;

  @override
  Future<void> play() async {
    await engine.resumePlayback();
  }

  @override
  Future<void> pause() async {
    await engine.pause();
    engine.publishPausedState();
  }

  @override
  Future<void> stop() async {
    await engine.powerOff();
  }
}

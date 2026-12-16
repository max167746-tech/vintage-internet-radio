/// Station data for the Vintage Internet Radio.
///
/// Each station carries a chain of stream URLs tried in order (fallback
/// chain). Stations marked with [radioBrowserQuery] additionally fetch live
/// URLs dynamically from the radio-browser.info directory when every static
/// URL fails.
class Station {
  const Station({
    required this.frequency,
    required this.name,
    required this.persianName,
    required this.urls,
    this.radioBrowserQuery,
  });

  /// Dial frequency shown on the amber scale, in MHz.
  final double frequency;

  final String name;
  final String persianName;

  /// Ordered fallback chain of stream URLs.
  final List<String> urls;

  /// Query term for the radio-browser.info station search, or null.
  final String? radioBrowserQuery;

  String get frequencyLabel => frequency.toStringAsFixed(1);
}

const String kRadioBrowserApi = 'https://de1.api.radio-browser.info';

const List<Station> kStations = [
  Station(
    frequency: 90.0,
    name: 'RADIO FARDA',
    persianName: 'رادیو فردا',
    radioBrowserQuery: 'Radio Farda',
    urls: [
      'https://stream.radiojar.com/cp13r2cpn3quv',
      'https://rfe21.akacast.akamaistream.net/7/751/437779/v1/ibb.akacast.akamaistream.net/rfe21',
      'http://rfe21.akacast.akamaistream.net/7/751/437779/v1/ibb.akacast.akamaistream.net/rfe21',
    ],
  ),
  Station(
    frequency: 94.5,
    name: 'IRAN INTL',
    persianName: 'ایران اینترنشنال',
    radioBrowserQuery: 'Iran International',
    urls: [
      'https://stream.radiojar.com/iintl_c',
      'https://radio.iraninternational.app/iintl_c',
      'http://radio.iraninternational.app/iintl_c',
    ],
  ),
  Station(
    frequency: 99.5,
    name: 'CHILL/AMBIENT',
    persianName: 'چیل‌اوت و امبینت',
    urls: [
      'https://ice1.somafm.com/groovesalad-128-mp3',
      'https://ice1.somafm.com/dronezone-128-mp3',
    ],
  ),
  Station(
    frequency: 104.5,
    name: 'JAZZ/CLASSICAL',
    persianName: 'جاز و کلاسیک',
    urls: [
      'https://stream.wqxr.org/wqxr',
      'https://q2stream.wqxr.org/q2',
      'https://ice1.somafm.com/secretagent-128-mp3',
    ],
  ),
];

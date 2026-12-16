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
    required this.urls,
    this.radioBrowserQuery,
  });

  /// Dial frequency shown on the amber scale, in MHz.
  final double frequency;

  final String name;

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
    radioBrowserQuery: 'Radio Farda',
    urls: [
      'https://n0e.radiojar.com/cp13r2cpn3quv',
      'https://stream.radiojar.com/cp13r2cpn3quv',
      'https://rfe-channel-04.akacast.akamaized.net/7/885/229654/v1/ibb.akacast.akamaized.net/rfe_channel_04',
    ],
  ),
  Station(
    frequency: 94.5,
    name: 'IRAN INTERNATIONAL',
    radioBrowserQuery: 'Iran International',
    urls: [
      'https://radio.iraninternational.app/iintl_c',
      'https://stream.radiojar.com/iintl_c',
      'https://stream.radiojar.com/dfnrphnr5f0uv',
      'https://n0a.radiojar.com/dfnrphnr5f0uv',
    ],
  ),
  Station(
    frequency: 99.5,
    name: 'CHILL',
    urls: [
      'https://ice2.somafm.com/groovesalad-128-mp3',
      'https://ice4.somafm.com/dronezone-128-mp3',
    ],
  ),
  Station(
    frequency: 104.5,
    name: 'JAZZ',
    urls: [
      'https://stream.wqxr.org/wqxr',
      'https://ice2.somafm.com/sonicuniverse-128-mp3',
    ],
  ),
];

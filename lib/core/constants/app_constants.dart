class AppConstants {
  static const String appName = 'Bonovela';

  /// Horizontal wordmark (icon + "Bonovela"), on white.
  static const String logoAsset = 'assets/images/logo_wordmark.png';

  /// Square app-icon artwork.
  static const String iconAsset = 'assets/images/app_icon.png';

  /// Backend base URL. Override with `--dart-define=API_URL=…` (e.g. a local
  /// server at http://10.0.2.2:8000); `--dart-define=API_URL=` (empty) runs
  /// the app on built-in sample data.
  static const String apiUrl = String.fromEnvironment('API_URL', defaultValue: 'https://bonovela.com');

  /// RevenueCat PUBLIC SDK keys (RevenueCat → Project settings → API keys):
  /// goog_… for the Play Store app, appl_… for the App Store app. Paste them
  /// here or pass --dart-define=RC_GOOGLE_KEY=… / RC_APPLE_KEY=… (Codemagic).
  /// Empty = in-app purchases are off.
  static const String revenueCatGoogleKey = String.fromEnvironment('RC_GOOGLE_KEY', defaultValue: '');
  static const String revenueCatAppleKey = String.fromEnvironment('RC_APPLE_KEY', defaultValue: '');

  /// Google Sign-In: the WEB OAuth client ID (Google Cloud → Credentials),
  /// used as serverClientId so Google returns an ID token for the backend.
  /// The same ID goes in the server's GOOGLE_CLIENT_IDS.
  static const String googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID', defaultValue: '');

  // Genre tabs used by Discover, Rank and Categories.
  static const List<String> genres = ['Werewolf', 'Romance', 'Mafia'];

  // Author rules; the backend enforces the same numbers (settings.BONOVELA).
  static const int synopsisMinWords = 50;
  static const int synopsisMaxWords = 300;
  static const int chapterMinWords = 600;
  static const int chapterMaxWords = 2000;
  static const int contractMinWords = 5000; // published words before Apply for Contract

  // Monetisation (mock).
  static const int freeChapters = 10;
  static const int chapterPrice = 15;
  static const String currency = '\$';

  // Drama episodes: the first few are free, then coins per episode
  // (free for Plus members).
  static const int freeEpisodes = 5;
  static const int episodePrice = 10;
}

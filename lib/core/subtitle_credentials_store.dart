import 'linux_secret_store.dart';

class SubtitleCredentialsStore {
  static const _apiKeyAccount = 'opensubtitles:api-key';
  static const _usernameAccount = 'opensubtitles:username';
  static const _passwordAccount = 'opensubtitles:password';

  static const _keyring = LinuxSecretStore(
    service: 'rein-player-subtitles',
    label: 'Rein Player subtitle provider credentials',
  );

  Future<String?> readOpenSubtitlesApiKey() => _read(_apiKeyAccount);

  Future<String?> readOpenSubtitlesUsername() => _read(_usernameAccount);

  Future<String?> readOpenSubtitlesPassword() => _read(_passwordAccount);

  Future<String?> readTranslationApiKey(String provider) =>
      _read('translation:$provider');

  Future<String?> readOpenAiTranscriptionApiKey() =>
      _read('transcription:openai');

  Future<void> saveTranslationApiKey(String provider, String apiKey) =>
      _saveOrDelete('translation:$provider', apiKey);

  Future<void> saveOpenAiTranscriptionApiKey(String apiKey) =>
      _saveOrDelete('transcription:openai', apiKey);

  Future<void> saveOpenSubtitles({
    required String apiKey,
    required String username,
    required String password,
  }) async {
    if (username.isEmpty != password.isEmpty) {
      throw const FormatException(
        'Enter both the OpenSubtitles username and password, or leave both blank.',
      );
    }
    await _saveOrDelete(_apiKeyAccount, apiKey);
    await _saveOrDelete(_usernameAccount, username);
    await _saveOrDelete(_passwordAccount, password);
  }

  Future<String?> _read(String account) async {
    final value = await _keyring.read(account);
    return value?.isEmpty ?? true ? null : value;
  }

  Future<void> _saveOrDelete(String account, String value) async {
    if (value.isEmpty) {
      await _keyring.delete(account);
      return;
    }
    await _keyring.store(account, value);
  }
}

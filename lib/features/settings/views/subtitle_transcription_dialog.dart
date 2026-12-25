import 'dart:io';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/subtitle_credentials_store.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';
import 'package:rein_player/utils/helpers/subtitle_transcription_service.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

enum _TranscriptionEngine { whisperCpp, customCli, openAi }

class SubtitleTranscriptionDialog extends StatefulWidget {
  const SubtitleTranscriptionDialog({super.key});

  @override
  State<SubtitleTranscriptionDialog> createState() =>
      _SubtitleTranscriptionDialogState();
}

class _SubtitleTranscriptionDialogState
    extends State<SubtitleTranscriptionDialog> {
  static const _settingsKey = 'subtitleTranscriptionSettings';
  final _credentials = SubtitleCredentialsStore();
  final _mediaController = TextEditingController();
  final _executableController = TextEditingController(text: 'whisper-cli');
  final _modelController = TextEditingController();
  final _argumentsController = TextEditingController(
    text: '-m\n{model}\n-f\n{input}\n--output-srt\n--output-file\n{output}',
  );
  final _languageController = TextEditingController(text: 'auto');
  final _apiKeyController = TextEditingController();
  final _service = const SubtitleTranscriptionService();
  _TranscriptionEngine _engine = _TranscriptionEngine.whisperCpp;
  bool _allowRemoteUpload = false;
  bool _loading = true;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _mediaController.dispose();
    _executableController.dispose();
    _modelController.dispose();
    _argumentsController.dispose();
    _languageController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final saved = GetStorage().read<Map<String, dynamic>>(_settingsKey);
      if (saved != null) {
        _engine = _TranscriptionEngine.values.firstWhere(
          (engine) => engine.name == saved['engine'],
          orElse: () => _TranscriptionEngine.whisperCpp,
        );
        _executableController.text =
            saved['executable'] as String? ?? 'whisper-cli';
        _modelController.text = saved['model'] as String? ?? '';
        _argumentsController.text =
            saved['arguments'] as String? ?? _argumentsController.text;
        _languageController.text = saved['language'] as String? ?? 'auto';
      }
      _apiKeyController.text =
          await _credentials.readOpenAiTranscriptionApiKey() ?? '';
    } catch (error) {
      if (mounted) _showFailure(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveSettings() async {
    await _credentials.saveOpenAiTranscriptionApiKey(
      _apiKeyController.text.trim(),
    );
    await GetStorage().write(_settingsKey, {
      'engine': _engine.name,
      'executable': _executableController.text.trim(),
      'model': _modelController.text.trim(),
      'arguments': _argumentsController.text,
      'language': _languageController.text.trim(),
    });
  }

  Future<void> _chooseMedia() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.media,
      allowMultiple: false,
    );
    final path = result?.files.single.path;
    if (path != null) _mediaController.text = path;
  }

  Future<void> _generate() async {
    setState(() => _working = true);
    Directory? temporaryDirectory;
    OpenAiTranscriptionApi? openAiApi;
    try {
      await _saveSettings();
      final mediaPath = _mediaController.text.trim();
      if (mediaPath.isEmpty || !await File(mediaPath).exists()) {
        throw const FormatException('Choose an existing audio or video file.');
      }
      if (_engine == _TranscriptionEngine.openAi && !_allowRemoteUpload) {
        throw const FormatException(
          'Confirm that you want to send extracted audio to OpenAI.',
        );
      }

      temporaryDirectory = await Directory.systemTemp.createTemp(
        'rein-player-transcription-',
      );
      final audioPath = await _service.extractAudio(
        mediaPath: mediaPath,
        outputPath: '${temporaryDirectory.path}/audio.mp3',
      );
      final outputBase = '${temporaryDirectory.path}/transcription';
      final language = _languageController.text.trim().isEmpty
          ? 'auto'
          : _languageController.text.trim();
      late final String subtitleContents;
      switch (_engine) {
        case _TranscriptionEngine.whisperCpp:
          subtitleContents = await _service.runWhisperCpp(
            executable: _executableController.text,
            modelPath: _modelController.text,
            audioPath: audioPath,
            outputBase: outputBase,
            language: language,
          );
          break;
        case _TranscriptionEngine.customCli:
          subtitleContents = await _service.runCustomCli(
            executable: _executableController.text,
            argumentTemplate: _argumentsController.text,
            audioPath: audioPath,
            outputBase: outputBase,
            modelPath: _modelController.text,
          );
          break;
        case _TranscriptionEngine.openAi:
          openAiApi = OpenAiTranscriptionApi(
            apiKey: _apiKeyController.text,
          );
          subtitleContents = await openAiApi.transcribe(
            audioPath: audioPath,
            language: language,
          );
          break;
      }

      final document = SubtitleDocument.parse(
        subtitleContents,
        format: SubtitleDocumentFormat.srt,
      );
      if (document.cues.isEmpty) {
        throw const FormatException('No subtitle cues were generated.');
      }
      final mediaName = mediaPath.split('/').last;
      final baseName = mediaName.contains('.')
          ? mediaName.substring(0, mediaName.lastIndexOf('.'))
          : mediaName;
      final savePath = await FilePicker.platform.saveFile(
        fileName: '$baseName.srt',
        type: FileType.custom,
        allowedExtensions: const ['srt'],
      );
      if (savePath == null) return;
      final normalizedPath =
          savePath.toLowerCase().endsWith('.srt') ? savePath : '$savePath.srt';
      await File(normalizedPath).writeAsString(
        document.serialize(),
        flush: true,
      );
      if (SettingsController.to.settings.playbackBackend ==
          PlaybackBackendKind.mpv) {
        await SubtitleController.to.loadSubtitleFromPath(normalizedPath);
      }
      if (mounted) {
        RpSnackbar.success(message: LocaleKeys.subtitleTranscriptionSaved.tr);
      }
    } catch (error) {
      if (mounted) _showFailure(error);
    } finally {
      openAiApi?.close();
      if (temporaryDirectory != null) {
        try {
          if (await temporaryDirectory.exists()) {
            await temporaryDirectory.delete(recursive: true);
          }
        } catch (error) {
          if (mounted) _showFailure(error);
        }
      }
      if (mounted) setState(() => _working = false);
    }
  }

  void _showFailure(Object error) {
    RpSnackbar.error(
      message: LocaleKeys.subtitleTranscriptionFailed.trParams({
        'error': error.toString(),
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Dialog(
      backgroundColor: RpColors.gray_900,
      child: SizedBox(
        width: math.min(size.width * 0.9, 650),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        LocaleKeys.subtitleTranscriptionTitle.tr,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: RpColors.white,
                            ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _mediaController,
                        decoration: InputDecoration(
                          labelText: LocaleKeys.subtitleTranscriptionMedia.tr,
                          suffixIcon: IconButton(
                            onPressed: _working ? null : _chooseMedia,
                            icon: const Icon(Icons.folder_open),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<_TranscriptionEngine>(
                        initialValue: _engine,
                        decoration: InputDecoration(
                          labelText: LocaleKeys.subtitleTranscriptionEngine.tr,
                        ),
                        items: [
                          DropdownMenuItem(
                            value: _TranscriptionEngine.whisperCpp,
                            child: Text(
                                LocaleKeys.subtitleTranscriptionWhisper.tr),
                          ),
                          DropdownMenuItem(
                            value: _TranscriptionEngine.customCli,
                            child:
                                Text(LocaleKeys.subtitleTranscriptionCustom.tr),
                          ),
                          DropdownMenuItem(
                            value: _TranscriptionEngine.openAi,
                            child:
                                Text(LocaleKeys.subtitleTranscriptionOpenAi.tr),
                          ),
                        ],
                        onChanged: _working
                            ? null
                            : (engine) {
                                if (engine != null) {
                                  setState(() => _engine = engine);
                                }
                              },
                      ),
                      if (_engine != _TranscriptionEngine.openAi) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _executableController,
                          decoration: InputDecoration(
                            labelText:
                                LocaleKeys.subtitleTranscriptionExecutable.tr,
                          ),
                        ),
                        TextField(
                          controller: _modelController,
                          decoration: InputDecoration(
                            labelText: LocaleKeys.subtitleTranscriptionModel.tr,
                          ),
                        ),
                        if (_engine == _TranscriptionEngine.customCli)
                          TextField(
                            controller: _argumentsController,
                            minLines: 3,
                            maxLines: 6,
                            decoration: InputDecoration(
                              labelText:
                                  LocaleKeys.subtitleTranscriptionArguments.tr,
                              helperText: LocaleKeys
                                  .subtitleTranscriptionArgumentsHelp.tr,
                            ),
                          ),
                      ],
                      const SizedBox(height: 12),
                      TextField(
                        controller: _languageController,
                        decoration: InputDecoration(
                          labelText:
                              LocaleKeys.subtitleTranscriptionLanguage.tr,
                          hintText: 'auto',
                        ),
                      ),
                      if (_engine == _TranscriptionEngine.openAi) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _apiKeyController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText:
                                LocaleKeys.subtitleTranscriptionApiKey.tr,
                          ),
                        ),
                        CheckboxListTile(
                          value: _allowRemoteUpload,
                          onChanged: _working
                              ? null
                              : (value) => setState(
                                    () => _allowRemoteUpload = value ?? false,
                                  ),
                          title: Text(
                            LocaleKeys.subtitleTranscriptionRemoteConsent.tr,
                            style: const TextStyle(color: RpColors.white_300),
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _working ? null : _generate,
                        icon: _working
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.graphic_eq),
                        label:
                            Text(LocaleKeys.subtitleTranscriptionGenerate.tr),
                      ),
                      TextButton(
                        onPressed:
                            _working ? null : () => Navigator.pop(context),
                        child: Text(LocaleKeys.close.tr),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

import 'dart:convert';
import 'dart:io';

class LinuxSecretStore {
  const LinuxSecretStore({
    required this.service,
    required this.label,
  });

  final String service;
  final String label;

  Future<void> store(String account, String value) async {
    final process = await _start([
      'store',
      '--label=$label',
      'service',
      service,
      'account',
      account,
    ]);
    final stderrFuture = process.stderr.transform(utf8.decoder).join();
    final stdoutFuture = process.stdout.transform(utf8.decoder).join();
    process.stdin.writeln(value);
    await process.stdin.close();
    final exitCode = await process.exitCode;
    final stderr = await stderrFuture;
    await stdoutFuture;
    if (exitCode != 0) {
      throw StateError(
        'Could not store a secret in the Linux keyring: ${stderr.trim()}',
      );
    }
  }

  Future<String?> read(String account) async {
    final result = await _run([
      'lookup',
      'service',
      service,
      'account',
      account,
    ]);
    final stderr = (result.stderr as String).trim();
    if (result.exitCode == 1 && stderr.isEmpty) return null;
    if (result.exitCode != 0) {
      throw StateError(
        'Could not read a secret from the Linux keyring: $stderr',
      );
    }
    final value = result.stdout as String;
    final secret =
        value.endsWith('\n') ? value.substring(0, value.length - 1) : value;
    return secret.isEmpty ? null : secret;
  }

  Future<void> delete(String account) async {
    final result = await _run([
      'clear',
      'service',
      service,
      'account',
      account,
    ]);
    final stderr = (result.stderr as String).trim();
    if (result.exitCode == 1 && stderr.isEmpty) return;
    if (result.exitCode != 0) {
      throw StateError(
        'Could not remove a secret from the Linux keyring: $stderr',
      );
    }
  }

  Future<Process> _start(List<String> arguments) async {
    try {
      return await Process.start('secret-tool', arguments, runInShell: false);
    } on ProcessException catch (error) {
      throw StateError(
        'The system keyring tool secret-tool is unavailable. '
        'Install the libsecret-tools package. $error',
      );
    }
  }

  Future<ProcessResult> _run(List<String> arguments) async {
    try {
      return await Process.run(
        'secret-tool',
        arguments,
        runInShell: false,
      );
    } on ProcessException catch (error) {
      throw StateError(
        'The system keyring tool secret-tool is unavailable. '
        'Install the libsecret-tools package. $error',
      );
    }
  }
}

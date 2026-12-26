import '../core/device.dart';

enum VoiceCommand { start, stop }

/// Finds commands in what is heard. The recogniser sends the same sentence
/// again and again while it grows, so each command is reported only once.
class VoiceCommandReader {
  static const _words = {
    'start': VoiceCommand.start,
    'begin': VoiceCommand.start,
    'resume': VoiceCommand.start,
    'continue': VoiceCommand.start,
    'stop': VoiceCommand.stop,
    'pause': VoiceCommand.stop,
  };

  VoiceCommand? _reported;

  VoiceCommand? read(Heard heard) {
    final command = heard.text
        .toLowerCase()
        .split(RegExp('[^a-z]+'))
        .map((word) => _words[word])
        .nonNulls
        .lastOrNull;
    final result = command == _reported ? null : command;
    _reported = heard.last ? null : command ?? _reported;
    return result;
  }
}

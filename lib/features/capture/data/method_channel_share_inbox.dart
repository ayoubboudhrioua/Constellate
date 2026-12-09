import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import '../domain/shared_files.dart';

/// The Android side of « Partager vers Constellate » (`SharedFilesReceiver.kt`),
/// reached over the `tn.supcom.constellate/share` channel. No package: a plain
/// MethodChannel.
class MethodChannelShareInbox implements ShareInbox {
  MethodChannelShareInbox([this._channel = const MethodChannel(channelName)]) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'arrived') _arrivals.add(null);
    });
  }

  static const String channelName = 'tn.supcom.constellate/share';

  final MethodChannel _channel;
  final _arrivals = StreamController<void>.broadcast();

  @override
  Stream<void> get arrivals => _arrivals.stream;

  @override
  Future<bool> hasPending() async => await _channel.invokeMethod<bool>('pending') ?? false;

  @override
  Future<SharedBatch?> take() async {
    final answer = await _channel.invokeMethod<Object?>('take');
    return answer == null ? null : SharedBatch.fromChannel(answer);
  }

  /// Deletes the copies, then their batch folder once it is empty.
  @override
  Future<void> forget(SharedBatch batch) async {
    final folders = <String>{};
    for (final path in batch.paths) {
      final file = File(path);
      folders.add(file.parent.path);
      try {
        await file.delete();
      } on FileSystemException {
        // Already gone.
      }
    }
    for (final folder in folders) {
      try {
        await Directory(folder).delete(); // not recursive: only if nothing else is in it
      } on FileSystemException {
        // Not empty, or already gone.
      }
    }
  }
}

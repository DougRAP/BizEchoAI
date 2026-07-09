import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The stages of the voice-to-post flow (all simulated for now — no mic or
/// AI call yet). Kept deliberately small: one enum of state, three actions.
enum VoiceStage { idle, recording, generating, result }

class VoiceState {
  const VoiceState({this.stage = VoiceStage.idle, this.seconds = 0});

  final VoiceStage stage;
  final int seconds; // elapsed recording time

  VoiceState copyWith({VoiceStage? stage, int? seconds}) => VoiceState(
        stage: stage ?? this.stage,
        seconds: seconds ?? this.seconds,
      );

  String get timeLabel {
    final m = seconds ~/ 60;
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class VoiceController extends Notifier<VoiceState> {
  Timer? _tick;
  Timer? _gen;

  @override
  VoiceState build() {
    ref.onDispose(() {
      _tick?.cancel();
      _gen?.cancel();
    });
    return const VoiceState();
  }

  void startRecording() {
    state = const VoiceState(stage: VoiceStage.recording, seconds: 0);
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(seconds: state.seconds + 1);
    });
  }

  void stopAndGenerate() {
    _tick?.cancel();
    state = state.copyWith(stage: VoiceStage.generating);
    _gen?.cancel();
    _gen = Timer(const Duration(milliseconds: 1700), () {
      state = state.copyWith(stage: VoiceStage.result);
    });
  }

  void reset() {
    _tick?.cancel();
    _gen?.cancel();
    state = const VoiceState();
  }
}

final voiceControllerProvider =
    NotifierProvider<VoiceController, VoiceState>(VoiceController.new);

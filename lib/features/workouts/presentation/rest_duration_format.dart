String formatRestDuration(Duration duration) {
  final seconds = duration.inSeconds;
  if (seconds == 0) return 'выкл.';
  final minutes = seconds ~/ 60;
  final remainingSeconds = seconds % 60;
  return [if (minutes > 0) '$minutes мин', if (remainingSeconds > 0) '$remainingSeconds с'].join(' ');
}

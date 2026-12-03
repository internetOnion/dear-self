import 'mood.dart';

enum TextTone { light, dark }

class Scene {
  final String id;
  final String name;
  final String? imageAsset;
  final String prompt;
  final Set<Mood> moods;
  final TextTone textTone;

  const Scene({
    required this.id,
    required this.name,
    this.imageAsset,
    required this.prompt,
    required this.moods,
    this.textTone = TextTone.light,
  });

  static const Scene fallback = Scene(
    id: 'default',
    name: 'Quiet Space',
    imageAsset: null,
    prompt: 'What is on your mind today?',
    moods: {},
    textTone: TextTone.dark,
  );
}

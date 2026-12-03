import 'package:dear_self/models/mood.dart';
import 'package:dear_self/models/scene.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Scene', () {
    const scene = Scene(
      id: 's-1',
      name: 'Forest',
      imageAsset: 'assets/scenes/forest.jpg',
      prompt: 'What made you feel at peace today?',
      moods: {Mood.calm, Mood.thoughtful},
      textTone: TextTone.dark,
    );

    test('should assign properties correctly', () {
      expect(scene.id, 's-1');
      expect(scene.name, 'Forest');
      expect(scene.imageAsset, 'assets/scenes/forest.jpg');
      expect(scene.prompt, 'What made you feel at peace today?');
      expect(scene.moods, {Mood.calm, Mood.thoughtful});
      expect(scene.textTone, TextTone.dark);
    });

    test('should default textTone to light', () {
      const defaultToneScene = Scene(
        id: 's-2',
        name: 'Beach',
        imageAsset: 'assets/scenes/beach.jpg',
        prompt: 'What made you smile?',
        moods: {Mood.happy},
      );

      expect(defaultToneScene.textTone, TextTone.light);
    });

    test('fallback should have expected values', () {
      expect(Scene.fallback.id, 'default');
      expect(Scene.fallback.name, 'Quiet Space');
      expect(Scene.fallback.imageAsset, isNull);
      expect(Scene.fallback.prompt, 'What is on your mind today?');
      expect(Scene.fallback.moods, isEmpty);
      expect(Scene.fallback.textTone, TextTone.dark);
    });
  });
}

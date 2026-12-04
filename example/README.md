# nib_components example

A Flutter gallery for the widgets in `nib_components`.

```bash
flutter pub get
flutter run
```

The example uses the package in the parent directory. The music player demo
expects your own audio at `assets/audio/track.mp3`; audio files are not included
in the published package.

## Test queue reordering on a Mac

The override pins the unpublished NibMotion candidate used by CI:

```sh
git clone --branch chore/flutter-3.50-motion-0.4.0 --single-branch https://github.com/oraclevs/nib_components.git
cd nib_components/example
cat > pubspec_overrides.yaml <<'EOF'
dependency_overrides:
  nib_motion:
    git:
      url: https://github.com/oraclevs/nib_motion.git
      ref: 55a58363d893862748e120b6f9139574ea9622c6
EOF
flutter create --no-pub --platforms=macos --project-name nib_components_example .
flutter pub get
flutter run -d macos
```

Open **Queue reorder and swipe test** at the top of the gallery, then open the
test queue. Drag from a song title or its handle. The other rows should move
while the pointer is down. Swipe a row left to remove it. This tests the
example's queue UI. An app using a release-only `NibDraggable.onDragEnd` still
needs the same reorderable-list change in its own screen.

Browse the [component catalog](https://www.nibmotion.xyz/components),
[examples](https://www.nibmotion.xyz/examples), and
[playground](https://www.nibmotion.xyz/playground/components/button).
For usage help, read the [documentation](https://www.nibmotion.xyz/docs/components/button).

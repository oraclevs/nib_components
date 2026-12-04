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

```sh
git clone https://github.com/oraclevs/nib_components.git
cd nib_components/example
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

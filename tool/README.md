# Asset scripts

You do not need these to run the game; their output is already in `assets`.
Run them from the project root with `gcc` and Python 3 (`numpy`, `scipy`,
`opencv-python`):

```
mkdir -p build/tool
gcc -O3 -ffast-math -shared -fPIC -o build/tool/libmap.so tool/map_renderer.c -lm
gcc -O3 -ffast-math -fopenmp -shared -fPIC -o build/tool/libsoldier.so tool/soldier_renderer.c -lm
gcc -O3 -ffast-math -fopenmp -shared -fPIC -o build/tool/libbuilding.so tool/building_renderer.c -lm
python3 tool/render_map.py all
python3 tool/render_buildings.py
python3 tool/render_icon.py
python3 tool/render_soldiers.py
python3 tool/render_foggy_frames.py
```

`render_map.py` takes the name of one map or `all`. It also writes
`lib/ui/maps/<name>_map.dart`; run `dart format lib` afterwards.

`night_and_dawn.py` turns the daytime camp picture into night and dawn. The raw
pictures it reads are not in the repository.

`render_audio.py` synthesizes all music and effects and needs `ffmpeg`. It uses
no recordings and no existing melodies.

```
python3 tool/render_audio.py
```

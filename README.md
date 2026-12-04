## qa-tower

### Overview:
* QA Tower is an original 2D vertical platformer built with Godot and GDScript;
* Test cases are platforms, bugs are planned enemies, and floors are grouped into Unit, Integration, and End-to-End zones.

### Requirements
* Godot 4.7.x (CI currently uses 4.7.2);
* GUT 9.7.1, included in `addons/gut`.

### Guidelines:
* Run the game:
  * Open `project.godot` in Godot;
  * Move with A/D and press Space to jump. Horizontal speed increases jump height.
* Run tests:
  * Create the results directory with `mkdir -p results` in Bash or `New-Item -ItemType Directory -Force results` in PowerShell;
  * Run `godot --headless -s addons/gut/gut_cmdln.gd` from the project root;
  * GUT runs tests under `res://tests` and writes JUnit XML to `results/junit.xml`.
* Export for the Web:
  * Create the output directory with `mkdir -p build/web` in Bash or `New-Item -ItemType Directory -Force build\web` in PowerShell;
  * Run `godot --headless --path . --export-release Web build/web/index.html` or use **Project > Export > Web**;
  * Use single-threaded export because GitHub Pages cannot set the cross-origin isolation headers required by Web threads;
  * The custom HTML shell displays “Loading...” while the engine initializes. The first load may otherwise show a black screen until the page is reloaded;
  * The Web build is large (about 40 MB before compression), so its first load is slow.

### Key Components
* Godot - Provides the 2D engine, Compatibility renderer, and WebGL 2.0 export;
* GDScript - Implements the player, tower generation, camera, and game state;
* GUT - Runs the automated GDScript tests and exports JUnit XML results.

### Dependencies
* Godot 4.7.x;
* GUT 9.7.x for Godot 4.7.

### Documentation
* Godot - https://docs.godotengine.org/en/4.7/
* GUT - https://gut.readthedocs.io/en/v9.7.1/

### FAQ / Troubleshooting
* Where can I find test results?
  * Locally, open `results/junit.xml`;
  * In GitHub Actions, download the `test-results` artifact.
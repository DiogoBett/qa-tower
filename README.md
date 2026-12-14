## qa-tower

![Repo Dashboard banner](./assets/banner.png)

> [!NOTE]
> Access the QA Tower Game on GitHub Pages: https://diogobett.github.io/qa-tower/

### Overview:
* QA Tower is a 2D vertical platformer built with Godot based on Icy Tower (2001);
* The controls are simple: A moves left, D moves right, and Space jumps;
* Keep climbing the tower or die - It gets harder as you go.

### Requirements
* Godot 4.7.2.

### Key Components
* Godot - Provides the 2D engine, Compatibility renderer, and WebGL 2.0 export;
* GDScript - Implements the player, tower generation, camera, game state, and shared runtime constants;
* GUT - Runs the automated GDScript tests and exports JUnit XML results;
* gdfmt - Formats GDScript and checks syntax and formatting from the Node.js CLI.

### Dependencies
* Godot 4.7.2;
* GUT 9.7.1;
* GDScript 0.1.0.

### Documentation
* Godot - https://docs.godotengine.org/en/4.7/
* GUT - https://gut.readthedocs.io/en/v9.7.1/

### FAQ / Troubleshooting
* Where can I find test results?
  * Locally -> open `results/junit.xml`;
  * GitHub Actions -> Download the `test_report` artifact.
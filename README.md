# WIND 3D — Portage C++17 / OpenGL 3.3 Core

Portage natif haute performance du jeu **WSV9.html** (simulation de windsurf et hydrofoil IQFoil), pensé pour tourner de façon fluide sur un PC modeste (**8 Go de RAM + GPU intégré Intel/AMD**).

> **Astuce :** Ne collez pas les fichiers dans le Bloc-notes Windows. Extrayez simplement l'archive `wind3d.zip` dans un dossier (par exemple `C:\wind3d`) puis lancez le script de compilation ou ouvrez le dossier avec Visual Studio / VS Code.

---

## Contenu du dossier

```text
wind3d/
├── CMakeLists.txt           # Configuration CMake (récupère GLFW, GLM, ImGui, miniaudio)
├── compiler_windows.bat     # Script de compilation en un clic pour Windows
├── compiler_unix.sh         # Script de compilation pour Linux / macOS
├── README.md                # Ce guide
├── .github/
│   └── workflows/
│       └── build-windows.yml # Compilation cloud gratuite -> wind3d.exe téléchargeable
└── src/
    ├── gl_min.hpp           # Chargeur OpenGL 3.3 Core sans dépendance externe
    ├── core.hpp             # Constantes, bruit procédural, ambiances HDR, états & physique
    ├── audio.hpp            # Synthétiseur procédural temps réel (miniaudio)
    ├── shaders.hpp          # Tous les shaders GLSL 330 (océan, ciel, SSAO, god rays, AgX)
    ├── world.hpp            # Physique 4 points, houle, chunks infinis, bathymétrie, course
    ├── geometry.hpp         # Maillages procéduraux (planche, foil, voile, îles, phare, yachts)
    ├── renderer.hpp         # Pipeline multi-passes HDR calibré iGPU + interface Dear ImGui
    └── main.cpp             # Point d'entrée GLFW 3.3 Core et boucle principale
```

---

## Obtenir wind3d.exe sans rien installer (GitHub Actions)

1. Créez un compte gratuit sur [github.com](https://github.com) puis cliquez sur **New repository** (nom : `wind3d`).
2. Envoyez tout le contenu du dossier `wind3d/` dans ce dépôt (**avec** le sous-dossier `.github/workflows/build-windows.yml`).
   *Astuce : si vous passez par le navigateur sans Git, créez le fichier manuellement via **Add file → Create new file**, nommez-le `.github/workflows/build-windows.yml` et collez son contenu.*
3. Ouvrez l'onglet **Actions** de votre dépôt : la compilation Windows se lance automatiquement (environ 3 minutes).
4. Une fois la coche verte affichée, cliquez sur la compilation puis téléchargez l'artefact **`wind3d-windows-exe`** : il contient directement **`wind3d.exe`**.

---

## Prérequis (une seule fois)

- **Git** (utilisé par CMake FetchContent pour télécharger GLFW, GLM, Dear ImGui et miniaudio lors de la première compilation).
- **CMake 3.16+**
- **Compilateur C++17** :
  - **Windows** : [Visual Studio Community](https://visualstudio.microsoft.com/) (cochez la charge de travail *Développement Desktop en C++*, qui inclut déjà MSVC + CMake + Git).
  - **Linux (Ubuntu/Debian)** : `sudo apt install build-essential cmake git libx11-dev libxrandr-dev libxinerama-dev libxcursor-dev libxi-dev libgl1-mesa-dev`
  - **macOS** : `xcode-select --install` puis `brew install cmake`

---

## Compilation rapide

### Windows (méthode la plus simple)
1. Extrayez `wind3d.zip` dans `C:\wind3d`.
2. Double-cliquez sur **`compiler_windows.bat`** (depuis un *Developer Command Prompt for VS* si `cmake` n'est pas dans le PATH).
3. L'exécutable généré se trouve dans : `build\Release\wind3d.exe`.

### Windows (ligne de commande manuelle)
```powershell
cmake -S . -B build
cmake --build build --config Release
.\build\Release\wind3d.exe
```

### Linux / macOS
```bash
chmod +x compiler_unix.sh
./compiler_unix.sh
./build/wind3d
```

---

## Commandes en jeu

| Touche | Action |
| :--- | :--- |
| **Z / ↑** | Border la voile / Frontloop (en vol) |
| **S / ↓** | Choquer la voile / Backloop (en vol) |
| **Q / D** ou **← / →** | Carve / Direction |
| **Shift** ou **P** | Pomper |
| **Espace** | Pop / Hop (saut sur clapot ou houle) |
| **V** | Power Jibe / Virement |
| **F** | Basculer Aileron (Slalom) / Foil (IQFoil) |
| **M** | Basculer Simu Pro / Confort |
| **T** | Trim manuel / assisté |
| **C** | Changer de caméra (4 vues dont Foil Cam) |
| **R** | Relancer la session / course |
| **Échap** | Menu / Fermer le panneau réglages |

---

## Optimisations intégrées pour GPU intégré (8 Go RAM)

Le pipeline OpenGL 3.3 Core dimensionne automatiquement les cibles de rendu hors-écran selon le profil (**Équilibré** ou **Ultra**) :

- **Réfraction sous-marine (`refractRT`)** : 50 % de la résolution fenêtre
- **Réflexion planaire (`reflRT`)** : 35 % (Équilibré) ou 50 % (Ultra)
- **Occlusion ambiante (`ssaoRT`)** : 50 % avec flou bilatéral guidé par la profondeur
- **Rayons volumétriques (`volRT`)** : 28 % (Équilibré) ou 40 % (Ultra) avec flou bilatéral
- **Bloom HDR (`bloomRT`)** : 25 %
- **Carte d'ombres (`shadowRT`)** : 1024×1024 (Équilibré) ou 2048×2048 (Ultra)
- **Zéro Garbage Collector** : allocation statique des tampons de vagues, particules et sillages.

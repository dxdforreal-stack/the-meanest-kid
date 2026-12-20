# Asset production

| Folder | Source contents | Tools |
| --- | --- | --- |
| `references/` | Reference boards and attribution notes | BeeRef |
| `models/` | Models, rigs and animation sources | Blender, Blockbench |
| `materials/` | Material graphs and texture sources | Material Maker, Blender, Krita, GIMP |
| `ui/` | Layered art, SVG masters, icons and sprites | Inkscape, Krita, GIMP, Pixelorama |
| `audio/` | Recordings, projects and music sources | Audacity, Ardour, LMMS |
| `video/` | Capture and editing projects | OBS Studio, Kdenlive |
| `exports/` | Reviewed files staged for Studio import | Roblox Studio via Vinegar |

## Automation and manual work

| Application | Programmable operations | Manual steps for this workflow |
| --- | --- | --- |
| Blender | Background CLI and Python for consistent mesh exports or renders | Authoring and reviewing geometry, UVs and rigs |
| Material Maker | Batch material export CLI, including a Blender target | Author graphs and review the maps |
| Krita | CLI format conversion and export | Paint, edit layers and review the final pixels |
| Inkscape | CLI export from SVG to PNG | Design artwork and review rasterization |
| Audacity | Macros or an optional scripting pipe where the build provides it | Record, trim, listen and export through the UI with the current setup |
| GIMP | Batch interpreters for Script-Fu and Python | Interactive painting and retouching |
| Blockbench | In-app JavaScript plugin API | Model and export manually in the current setup |
| Pixelorama | Manual workflow here | Draw and export sprites |
| BeeRef | Manual workflow here | Organize and annotate reference boards |
| Ardour | Lua scripting in the DAW | Arrange, mix and approve audio |
| LMMS | CLI rendering where the packaged build exposes it | Compose and review project playback |
| Kdenlive | Render scripts for prepared projects | Edit the timeline and choose render settings |
| OBS Studio | WebSocket controls when enabled | Configure capture sources and review recordings |
| Roblox Studio | MCP inspection, screenshots, logs and playtests verified | Pick files, review importer options and approve uploads in the Studio workflow below |

The five authoring Flatpaks were found. The Inkscape launch probe failed on a
read-only application directory. The creative export commands and Studio
import path still need an end-to-end run in the normal desktop session.

[Blender CLI](https://docs.blender.org/manual/en/latest/advanced/command_line/arguments.html) ·
[Material Maker CLI](https://rodzill4.github.io/material-maker/doc/command_line.html) ·
[Krita CLI](https://docs.krita.org/en/reference_manual/linux_command_line.html) ·
[Inkscape CLI](https://wiki.inkscape.org/wiki/index.php/Using_the_Command_Line) ·
[Audacity scripting](https://manual.audacityteam.org/man/scripting.html)

## Export and review

Create one folder under `assets/exports/` per asset and revision, such as
`sample-panel/v001/`. Use the same asset name on the source, export and review
record. Retain editable sources and note the creator, license and attribution
for third-party work. Store temporary renders and large captures outside Git.

| Source | Export for Roblox | Review before import |
| --- | --- | --- |
| Blender `.blend` | Export selected objects as FBX or glTF. Apply transforms as appropriate and preserve intentional origin, UVs and rig settings. | Check scale, pivot, orientation, normals and animation selection. |
| Material Maker graph | Export individual PNG maps for color, normal, roughness and metalness. For a Blender preset, inspect the exported channels before use. | Use OpenGL tangent-space normals and separate grayscale roughness and metalness maps. Inspect seams and UVs. |
| Krita `.kra` | Export a flattened PNG at the intended size with alpha where needed. | Check transparency, edge bleed and texture color. Preserve the layered source. |
| Inkscape `.svg` | Export the artwork as PNG at its intended pixel dimensions. | Verify crop, contrast and transparency against both light and dark backgrounds. |
| Audacity `.aup3` | Export the intended section as WAV or OGG at 48 kHz or lower. | Check clipping, quiet tails and loop seams. Use mono for an individual positional sound where appropriate. |

Terminal examples from the repository root, using sample file paths:

```bash
mkdir -p assets/exports/sample-panel/v001
flatpak run org.inkscape.Inkscape assets/ui/sample-panel.svg \
  --export-type=png --export-width=512 \
  --export-filename=assets/exports/sample-panel/v001/sample-panel-icon.png
flatpak run org.kde.krita assets/ui/sample-panel.kra --export \
  --export-filename assets/exports/sample-panel/v001/sample-panel-texture.png
flatpak run io.github.RodZill4.Material-Maker --export-material --target Blender \
  -o assets/exports/sample-panel/v001 assets/materials/sample-panel.ptex
```

For Blender, use **File → Export → FBX** and enable selected objects for the
first export. For Audacity, use **File → Export Audio** and choose the local
WAV or OGG file destination. Inspect the staged files locally.

## Import and track

1. Open a disposable local place for the first geometry review. Use
   **File → Import**, select the FBX or glTF, and review the importer preview.
   Clear **Upload to Roblox** and **Import as Package** for a geometry trial
   where the options are shown. Cancel if the importer requires an upload
   before the planned local check can proceed.
2. For approved production uploads, choose the intended experience owner in
   the Studio importer and import reviewed meshes, PNGs and audio. Copy each
   resulting ID from the importer only after the asset is ready to use.
   Images and audio can require Roblox asset uploads and access permission.
   This Phase 1.5 check leaves those uploads pending.
3. Apply the maps to the mesh's `SurfaceAppearance` using `ColorMap`,
   `NormalMap`, `RoughnessMap` and `MetalnessMap`. Use an `ImageLabel` for
   a UI PNG and a test `Sound` for audio. Verify under the intended owner
   that referenced assets load in a test session. Check image edges, sound
   playback, mesh scale and pivots.
4. Save an `import.md` beside the reviewed export with the row below.
   Record the asset owner, ID and moderation status per uploaded file, or
   record `pending` while it stays local. Save the scene locally if needed.

| Source and revision | Export | Creator and usage terms | Target and owner | Roblox ID | Review status |
| --- | --- | --- | --- | --- | --- |
| Relative path and source revision | Staged filename | Attribution or license | Studio object path and owner | Pending until approved | Preview, imported, playback checked |

[Roblox Importer](https://create.roblox.com/docs/studio/importer) ·
[Texture specifications](https://create.roblox.com/docs/art/modeling/texture-specifications) ·
[Audio requirements](https://create.roblox.com/docs/audio/assets)

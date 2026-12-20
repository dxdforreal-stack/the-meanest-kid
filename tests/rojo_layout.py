"""Verify the paths Rojo emits in both its sourcemap and Studio place file."""

import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path


def find_mapped(node, path):
    for name, class_name in path:
        node = next(
            child
            for child in node.get("children", [])
            if child["name"] == name and child["className"] == class_name
        )
    return node


def find_built(node, path):
    for name, class_name in path:
        node = next(
            child
            for child in node.findall("Item")
            if child.get("class") == class_name
            and child.findtext("Properties/string[@name='Name']") == name
        )
    return node


def main(sourcemap, place):
    mapped = json.loads(Path(sourcemap).read_text(encoding="utf-8"))
    built = ET.parse(place).getroot()
    namespace = ("MeanestKid", "Folder")
    paths = (
        (
            ("ReplicatedStorage", "ReplicatedStorage"),
            namespace,
            ("ProjectInfo", "ModuleScript"),
        ),
        (("ServerScriptService", "ServerScriptService"), namespace),
        (
            ("StarterPlayer", "StarterPlayer"),
            ("StarterPlayerScripts", "StarterPlayerScripts"),
            namespace,
        ),
    )

    for path in paths:
        try:
            find_mapped(mapped, path)
            find_built(built, path)
        except StopIteration:
            location = ".".join(name for name, _ in path)
            raise SystemExit(f"Missing or incorrectly typed Rojo instance: {location}")

    shared_path = paths[0]
    source_path = "src/shared/ProjectInfo.luau"
    if source_path not in find_mapped(mapped, shared_path).get("filePaths", []):
        raise SystemExit(f"Rojo sourcemap does not point ProjectInfo to {source_path}")

    module = find_built(built, shared_path)
    source = module.findtext("Properties/*[@name='Source']")
    if source != Path(source_path).read_text(encoding="utf-8"):
        raise SystemExit("The built ModuleScript differs from the source file")

    print("PASS: Rojo sourcemap and place agree on all three source mounts")


if __name__ == "__main__":
    main(*sys.argv[1:])

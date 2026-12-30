"""Copy just the Synty models this game uses into assets/Synty (which git ignores).

    python tools/copy_synty.py "path/to/your/assets/Synty"

The packs are licensed, so they must never be committed to a public repository. Without
them the game still runs, on its own simpler models. Names come from the scripts: every
"SM_..." model and every "PolygonShops_..." texture mentioned in scripts/ is copied, along with whatever it needs.
"""
import re
import shutil
import sys
from pathlib import Path

GAME = Path(__file__).resolve().parent.parent
OUT = GAME / "assets" / "Synty"
PACKS = ["PolygonShops", "PolygonCity"]
REF = re.compile(r'res://assets/Synty/([^"]+)', re.I)


def main() -> None:
    src = Path(sys.argv[1])
    code = "\n".join(p.read_text(encoding="utf-8") for p in (GAME / "scripts").rglob("*.gd"))
    wanted = set(re.findall(r'"(SM_\w+)"', code))
    textures = set(re.findall(r'"(PolygonShops_\w+)"', code))
    index: dict[str, Path] = {}
    for pack in reversed(PACKS):  # PolygonShops wins when both have a name
        for p in (src / pack / "Prefabs").rglob("*.tscn"):
            index[p.stem] = p
    for start in re.findall(r'"(SM_\w+)%d"', code):  # names finished with a number
        wanted |= {n for n in index if re.fullmatch(start + r"\d", n)}
    missing = sorted(wanted - index.keys())
    if missing:
        print("Not in the packs:", ", ".join(missing))
    todo = [index[n] for n in sorted(wanted & index.keys())]
    todo += [src / "PolygonShops" / "Textures" / f"{t}.png" for t in sorted(textures)]
    done: set[str] = set()
    size = 0
    while todo:
        p = todo.pop()
        rel = p.relative_to(src)
        if str(rel).lower() in done:
            continue
        done.add(str(rel).lower())
        if not p.exists():
            print("Missing file:", rel)
            continue
        to = OUT / rel
        to.parent.mkdir(parents=True, exist_ok=True)
        if p.suffix in (".tscn", ".tres"):
            text = p.read_text(encoding="utf-8")
            todo += [src / r for r in REF.findall(text)]
            to.write_text(text.replace("res://Assets/", "res://assets/"), encoding="utf-8", newline="\n")
        else:
            shutil.copy2(p, to)
        size += p.stat().st_size
        settings = p.with_name(p.name + ".import")
        if settings.exists():
            text = settings.read_text(encoding="utf-8").replace("res://Assets/", "res://assets/")
            to.with_name(settings.name).write_text(text, encoding="utf-8", newline="\n")
    print(f"Copied {len(done)} files, {size / 1e6:.0f} MB, to {OUT}")


if __name__ == "__main__":
    main()

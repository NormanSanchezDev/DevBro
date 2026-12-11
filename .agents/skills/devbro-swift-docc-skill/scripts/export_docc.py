"""Export DocC documentation from the DevBro Xcode workspace."""

import argparse
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[4]
MODULES = ("DevBro", "DBData", "DBDomain", "DBPresentation", "DBDesignSystem", "DBCore")


def run(command: list[str], log: Path) -> None:
    with log.open("w", encoding="utf-8") as stream:
        result = subprocess.run(
            ["rtk", "proxy", *command],
            cwd=ROOT,
            stdout=stream,
            stderr=subprocess.STDOUT,
            check=False,
        )
    if result.returncode:
        lines = log.read_text(encoding="utf-8", errors="replace").splitlines()
        diagnostics = [line for line in lines if "error:" in line.lower()]
        print("\n".join(diagnostics or lines[-15:]), file=sys.stderr)
        raise RuntimeError(f"{command[0]} exited {result.returncode}. See {log}")


def build_archives(modules: tuple[str, ...], derived: Path, logs: Path) -> list[Path]:
    products = derived / "Build" / "Products" / "Debug-iphonesimulator"
    archives = []
    for module in modules:
        archive = products / f"{module}.doccarchive"
        if not archive.is_dir():
            print(f"Building documentation for {module}", flush=True)
            run(
                [
                    "xcodebuild", "docbuild",
                    "-workspace", str(ROOT / "DevBro.xcworkspace"),
                    "-scheme", module,
                    "-configuration", "Debug",
                    "-destination", "generic/platform=iOS Simulator",
                    "-derivedDataPath", str(derived),
                    "CODE_SIGNING_ALLOWED=NO",
                    "OTHER_DOCC_FLAGS=$(inherited) --warnings-as-errors",
                ],
                logs / f"{module}.log",
            )
        module_page = archive / "data" / "documentation" / f"{module.lower()}.json"
        if not module_page.is_file():
            raise RuntimeError(f"DocC did not produce the landing page for {module}: {module_page}")
        archives.append(archive)
    return archives


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scope", choices=("all", *MODULES), help="Module or all project documentation")
    parser.add_argument("--format", choices=("archive", "html", "both"), default="archive")
    parser.add_argument("--hosting-base-path", default="", help="URL subpath for the HTML export")
    parser.add_argument("--output", type=Path, default=ROOT / "build" / "docc", help="Parent export directory")
    args = parser.parse_args()
    if args.hosting_base_path and args.format == "archive":
        parser.error("--hosting-base-path requires --format html or --format both")

    modules = MODULES if args.scope == "all" else (args.scope,)
    try:
        output = args.output.resolve()
        output.mkdir(parents=True, exist_ok=True)
        release = Path(tempfile.mkdtemp(prefix=f"{args.scope}-", dir=output))
        logs = release / "logs"
        logs.mkdir()
        with tempfile.TemporaryDirectory(prefix="devbro-docc-") as work_dir:
            work = Path(work_dir)
            archives = build_archives(modules, work / "DerivedData", logs)
            selected = archives[0]
            if args.scope == "all":
                selected = work / "DevBro-Documentation.doccarchive"
                run(
                    [
                        "xcrun", "docc", "merge", *map(str, archives),
                        "--synthesized-landing-page-name", "DevBro",
                        "--output-path", str(selected),
                    ],
                    logs / "merge.log",
                )

            if args.format in ("archive", "both"):
                shutil.copytree(selected, release / selected.name)
                if args.scope == "all":
                    for archive in archives:
                        shutil.copytree(archive, release / "modules" / archive.name)

            if args.format in ("html", "both"):
                site = release / "site"
                command = [
                    "xcrun", "docc", "process-archive", "transform-for-static-hosting",
                    str(selected), "--output-path", str(site),
                ]
                if args.hosting_base_path:
                    command.extend(["--hosting-base-path", args.hosting_base_path])
                run(command, logs / "html.log")
                if not (site / "index.html").is_file():
                    raise RuntimeError(f"DocC did not produce the HTML entry point: {site}")
        print(f"Documentation exported to {release}")
    except (OSError, RuntimeError) as error:
        print(f"Export failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())

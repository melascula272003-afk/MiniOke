#!/usr/bin/env python3
"""MiniOke licensed-content ingest CLI.

Examples:
  python ingest.py --source local --folder "D:\\Music\\Licensed" --target 20 --dry-run
  python ingest.py --source jamendo --target 1000 --upload
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from minioke_pipeline.adapters.base import SourceAdapter  # noqa: E402
from minioke_pipeline.adapters.jamendo import JamendoAdapter  # noqa: E402
from minioke_pipeline.adapters.licensed_provider import (  # noqa: E402
    LicensedProviderAdapter,
)
from minioke_pipeline.adapters.local_folder import LocalFolderAdapter  # noqa: E402
from minioke_pipeline.pipeline import Pipeline, PipelineConfig  # noqa: E402
from minioke_pipeline.sinks import JsonlSink  # noqa: E402
from minioke_pipeline.storage import LocalStorage, SupabaseStorage  # noqa: E402


def build_adapter(args: argparse.Namespace) -> SourceAdapter:
    if args.source == "jamendo":
        return JamendoAdapter()
    if args.source == "local":
        if not args.folder:
            raise SystemExit("--folder is required for --source local")
        return LocalFolderAdapter(args.folder)
    if args.source == "licensed":
        return LicensedProviderAdapter()
    raise SystemExit(f"Unknown source: {args.source}")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Ingest licensed karaoke tracks (validate, stems, transcode, store)."
    )
    parser.add_argument(
        "--source", required=True, choices=["jamendo", "local", "licensed"]
    )
    parser.add_argument("--target", type=int, default=1000, help="tracks to process")
    parser.add_argument("--folder", help="source folder for --source local")
    parser.add_argument("--dry-run", action="store_true", help="validate only, no audio")
    parser.add_argument("--concurrency", type=int, default=4)
    parser.add_argument("--out", default="pipeline/out", help="local asset output dir")
    parser.add_argument("--work", default="pipeline/work", help="scratch dir")
    parser.add_argument("--report", default="pipeline/report.json")
    parser.add_argument("--state", default="pipeline/state.json")
    parser.add_argument("--jsonl", default="pipeline/out/catalog.jsonl")
    parser.add_argument(
        "--upload",
        action="store_true",
        help="upload assets to Supabase Storage instead of the local folder",
    )
    parser.add_argument("--keep-working", action="store_true")
    parser.add_argument("--fail-on-rejected", action="store_true")
    args = parser.parse_args(argv)

    adapter = build_adapter(args)

    storage = LocalStorage(args.out)
    if args.upload:
        import os

        storage = SupabaseStorage(
            supabase_url=os.environ.get("SUPABASE_URL", ""),
            service_role_key=os.environ.get("SUPABASE_SERVICE_ROLE_KEY", ""),
        )

    config = PipelineConfig(
        adapter=adapter,
        target=max(1, args.target),
        dry_run=args.dry_run,
        work_dir=Path(args.work),
        output_dir=Path(args.out),
        report_path=Path(args.report),
        state_path=Path(args.state),
        concurrency=max(1, args.concurrency),
        keep_working=args.keep_working,
        storage=storage,
        sink=JsonlSink(args.jsonl),
    )
    report = Pipeline(config).run()

    print(
        f"source={report.source} processed={len(report.processed)} "
        f"rejected={len(report.rejected)} skipped={report.skipped} "
        f"dry_run={report.dry_run}"
    )
    print(f"report: {config.report_path}")
    for rejection in report.rejected[:10]:
        print(
            f"  rejected {rejection.track.source_track_id} "
            f"({rejection.track.title}): {', '.join(rejection.reasons)}"
        )

    if args.fail_on_rejected and report.rejected:
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

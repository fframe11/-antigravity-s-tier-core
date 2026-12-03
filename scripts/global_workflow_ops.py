#!/usr/bin/env python3
"""Global machine-level Auto-Swarm workflow operations (pure Python 3.10+ stdlib).

Runs directly from ~/.gemini/scripts/ against ANY project directory without
requiring .agents/ or backup/ folders inside the target project.
State is stored under ~/.gemini/workflow_state/<project_slug_hash>/ by default,
or inside <project>/.agents/ck and <project>/backup if --local-project is used.
"""
from __future__ import annotations

import argparse
import difflib
import hashlib
import json
import os
import re
import shutil
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any

MAX_CHECKPOINTS = 15
BACKUP_RETENTION_DAYS = 30
SKIP_DIRS = {".git", "node_modules", ".next", "dist", "build", "__pycache__", ".venv", ".turbo"}


def utc_now() -> datetime:
    return datetime.now(timezone.utc)


def utc_stamp(dt: datetime | None = None) -> str:
    return (dt or utc_now()).strftime("%Y%m%dT%H%M%S%fZ")


def utc_iso(dt: datetime | None = None) -> str:
    return (dt or utc_now()).strftime("%Y-%m-%dT%H:%M:%S.%fZ")


def slugify(text: str) -> str:
    cleaned = re.sub(r"[^a-zA-Z0-9_-]+", "_", text.strip().lower()).strip("_")
    return cleaned[:48] or "task"


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def safe_resolve_under(base: Path, rel_path: str) -> Path:
    """Resolve a relative manifest path and enforce containment inside base."""
    candidate = (base / rel_path).resolve()
    base_resolved = base.resolve()
    try:
        candidate.relative_to(base_resolved)
    except ValueError as exc:
        raise ValueError(f"Path escapes base directory: {rel_path}") from exc
    return candidate


def resolve_state_root(project_dir: Path, state_home: Path | None = None) -> Path:
    resolved = project_dir.resolve()
    key = hashlib.sha256(str(resolved).lower().encode("utf-8")).hexdigest()[:12]
    slug = slugify(resolved.name)
    base = state_home or (Path.home() / ".gemini" / "workflow_state")
    root = base / f"{slug}_{key}"
    root.mkdir(parents=True, exist_ok=True)
    return root


def prune_backups(backup_root: Path, keep_days: int = BACKUP_RETENTION_DAYS, apply: bool = False) -> dict[str, Any]:
    if not backup_root.exists():
        return {"deleted": [], "kept": 0, "reclaimable_bytes": 0}
    cutoff = utc_now() - timedelta(days=keep_days)
    deleted: list[str] = []
    kept = 0
    reclaimable = 0
    for entry in sorted(backup_root.iterdir()):
        if not entry.is_dir():
            continue
        manifest_path = entry / "manifest.json"
        created_at: datetime | None = None
        if manifest_path.exists():
            try:
                data = json.loads(manifest_path.read_text(encoding="utf-8"))
                raw_ts = data.get("created_at", "")
                if raw_ts:
                    created_at = datetime.fromisoformat(raw_ts.replace("Z", "+00:00"))
            except (OSError, ValueError):
                created_at = None
        if created_at is None:
            created_at = datetime.fromtimestamp(entry.stat().st_mtime, tz=timezone.utc)
        if created_at < cutoff:
            size = sum(f.stat().st_size for f in entry.rglob("*") if f.is_file())
            reclaimable += size
            if apply:
                shutil.rmtree(entry, ignore_errors=False)
            deleted.append(entry.name)
        else:
            kept += 1
    return {"deleted": deleted, "kept": kept, "reclaimable_bytes": reclaimable}


def cmd_backup(args: argparse.Namespace) -> int:
    project_dir = Path(args.project_dir).resolve()
    state_root = resolve_state_root(project_dir, Path(args.state_home) if args.state_home else None)
    backup_root = state_root / "backup"
    backup_root.mkdir(parents=True, exist_ok=True)

    pruned = prune_backups(backup_root, BACKUP_RETENTION_DAYS, apply=True)
    stamp = utc_stamp()
    topic = slugify(args.topic)
    target_dir = backup_root / f"{stamp}_{topic}"
    files_dir = target_dir / "files"
    files_dir.mkdir(parents=True, exist_ok=True)

    entries: list[dict[str, Any]] = []
    for raw_target in args.files:
        candidate = Path(raw_target)
        abs_target = candidate.resolve() if candidate.is_absolute() else (project_dir / candidate).resolve()
        try:
            rel_path = abs_target.relative_to(project_dir).as_posix()
        except ValueError:
            rel_path = abs_target.name
        if abs_target.exists() and abs_target.is_file():
            dest = files_dir / rel_path
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(abs_target, dest)
            entries.append({
                "path": rel_path,
                "abs_path": str(abs_target),
                "status": "backed_up",
                "sha256": sha256_file(abs_target),
            })
        else:
            entries.append({
                "path": rel_path,
                "abs_path": str(abs_target),
                "status": "absent",
                "sha256": None,
            })

    manifest = {
        "schema_version": 1,
        "created_at": utc_iso(),
        "topic": args.topic,
        "project_dir": str(project_dir),
        "entries": entries,
    }
    (target_dir / "manifest.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"[Backup] Created {target_dir} ({len(entries)} entries, pruned={len(pruned['deleted'])})")
    return 0


def cmd_rollback(args: argparse.Namespace) -> int:
    project_dir = Path(args.project_dir).resolve()
    state_root = resolve_state_root(project_dir, Path(args.state_home) if args.state_home else None)
    backup_dir = Path(args.backup)
    if not backup_dir.is_absolute():
        candidate = state_root / "backup" / args.backup
        backup_dir = candidate if candidate.exists() else backup_dir.resolve()
    manifest_path = backup_dir / "manifest.json"
    if not manifest_path.exists():
        print(f"[Error] manifest.json not found in {backup_dir}", file=sys.stderr)
        return 1

    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    files_root = (backup_dir / "files").resolve()
    restore_count = 0
    remove_count = 0
    for entry in manifest.get("entries", []):
        rel_path = entry["path"]
        try:
            target = safe_resolve_under(project_dir, rel_path)
            src = safe_resolve_under(files_root, rel_path)
        except ValueError as exc:
            print(f"[Error] {exc}", file=sys.stderr)
            return 1
        status = entry.get("status")
        if status == "backed_up":
            if not src.exists():
                print(f"[Error] Missing backup file: {src}", file=sys.stderr)
                return 1
            expected = entry.get("sha256")
            if expected and sha256_file(src) != expected:
                print(f"[Error] SHA-256 mismatch on backup copy: {src}", file=sys.stderr)
                return 1
            if args.apply:
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, target)
            restore_count += 1
        elif status == "absent":
            if target.exists():
                if args.apply:
                    target.unlink()
                remove_count += 1
    mode = "Applied" if args.apply else "Dry-Run"
    print(f"[Rollback {mode}] source={backup_dir.name} restore={restore_count} remove={remove_count}")
    return 0


def cmd_diff(args: argparse.Namespace) -> int:
    project_dir = Path(args.project_dir).resolve()
    state_root = resolve_state_root(project_dir, Path(args.state_home) if args.state_home else None)
    backup_root = state_root / "backup"
    if not backup_root.exists():
        print("[Diff] No backups found for this project.")
        return 0
    backups = sorted([d for d in backup_root.iterdir() if d.is_dir() and (d / "manifest.json").exists()])
    if not backups:
        print("[Diff] No backup manifests found.")
        return 0
    latest = backups[-1]
    manifest = json.loads((latest / "manifest.json").read_text(encoding="utf-8"))
    files_root = (latest / "files").resolve()
    diff_lines: list[str] = []
    for entry in manifest.get("entries", []):
        rel = entry["path"]
        try:
            cur = safe_resolve_under(project_dir, rel)
            old = safe_resolve_under(files_root, rel)
        except ValueError as exc:
            print(f"[Error] {exc}", file=sys.stderr)
            return 1
        old_lines = old.read_text(encoding="utf-8", errors="replace").splitlines(keepends=True) if old.exists() else []
        cur_lines = cur.read_text(encoding="utf-8", errors="replace").splitlines(keepends=True) if cur.exists() else []
        diff_lines.extend(difflib.unified_diff(old_lines, cur_lines, fromfile=f"a/{rel}", tofile=f"b/{rel}", n=1))
    output_text = "".join(diff_lines)
    if args.output:
        out_path = Path(args.output)
        if not out_path.is_absolute():
            out_path = state_root / "diffs" / out_path
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(output_text, encoding="utf-8")
        print(f"[Diff] Wrote {len(diff_lines)} lines to {out_path}")
    else:
        sys.stdout.write(output_text)
    return 0


def cmd_log_turn(args: argparse.Namespace) -> int:
    project_dir = Path(args.project_dir).resolve()
    state_root = resolve_state_root(project_dir, Path(args.state_home) if args.state_home else None)
    ck_dir = state_root / "ck"
    history_dir = ck_dir / "history"
    history_dir.mkdir(parents=True, exist_ok=True)

    existing_hist = sorted(history_dir.glob("context_*.json"))
    seq = len(existing_hist) + 1
    if existing_hist:
        m = re.search(r"_(\d+)\.json$", existing_hist[-1].name)
        if m:
            seq = int(m.group(1)) + 1

    payload = {
        "schema_version": 1,
        "saved_at": utc_iso(),
        "project_dir": str(project_dir),
        "title": args.title,
        "summary": args.summary,
        "next_steps": args.next or [],
        "status": "ACTIVE",
    }
    snap_path = history_dir / f"context_{utc_stamp()}_{seq:04d}.json"
    snap_path.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    (ck_dir / "context.json").write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    # Enforce FIFO rolling 15 cap
    all_snaps = sorted(history_dir.glob("context_*.json"))
    while len(all_snaps) > MAX_CHECKPOINTS:
        oldest = all_snaps.pop(0)
        oldest.unlink(missing_ok=True)

    md_lines = [
        f"# Checkpoint ({project_dir.name})",
        f"- **Updated:** {payload['saved_at']}",
        f"- **Title:** {args.title}",
        f"- **Summary:** {args.summary}",
        f"- **History Slots:** {len(all_snaps)}/{MAX_CHECKPOINTS}",
    ]
    if payload["next_steps"]:
        md_lines.append("- **Next:** " + "; ".join(payload["next_steps"]))
    (ck_dir / "CONTEXT.md").write_text("\n".join(md_lines) + "\n", encoding="utf-8")
    print(f"[LogTurn] Saved checkpoint {snap_path.name} ({len(all_snaps)}/{MAX_CHECKPOINTS})")
    return 0


def cmd_handoff(args: argparse.Namespace) -> int:
    project_dir = Path(args.project_dir).resolve()
    state_root = resolve_state_root(project_dir, Path(args.state_home) if args.state_home else None)
    ck_dir = state_root / "ck"
    ck_dir.mkdir(parents=True, exist_ok=True)

    handoff_md = ck_dir / "HANDOFF.md"
    lines = [
        f"# Session Handoff ({project_dir.name})",
        f"- **Created:** {utc_iso()}",
        f"- **Project Dir:** `{project_dir}`",
        f"- **Objective:** {args.objective}",
    ]
    if args.next:
        lines.append("- **Next Steps:**")
        for item in args.next:
            lines.append(f"  - {item}")
    handoff_md.write_text("\n".join(lines) + "\n", encoding="utf-8")

    ctx_file = ck_dir / "context.json"
    ctx = json.loads(ctx_file.read_text(encoding="utf-8")) if ctx_file.exists() else {}
    ctx["status"] = "HANDOFF_READY"
    ctx["active_handoff"] = str(handoff_md)
    ctx["handoff_at"] = utc_iso()
    ctx_file.write_text(json.dumps(ctx, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"[Handoff] Created {handoff_md}")
    print(f"[Starter Prompt] Resume project at `{project_dir}`. Read `{handoff_md}` first and continue: {args.objective}")
    return 0


def cmd_status(args: argparse.Namespace) -> int:
    project_dir = Path(args.project_dir).resolve()
    state_root = resolve_state_root(project_dir, Path(args.state_home) if args.state_home else None)
    ctx_file = state_root / "ck" / "context.json"
    backup_root = state_root / "backup"
    b_count = len([d for d in backup_root.iterdir() if d.is_dir()]) if backup_root.exists() else 0
    if ctx_file.exists():
        ctx = json.loads(ctx_file.read_text(encoding="utf-8"))
        print(f"[Status] project={project_dir.name} state={ctx.get('status')} saved_at={ctx.get('saved_at')} title={ctx.get('title')} backups={b_count}")
    else:
        print(f"[Status] project={project_dir.name} state=EMPTY backups={b_count} root={state_root}")
    return 0


def cmd_prune(args: argparse.Namespace) -> int:
    project_dir = Path(args.project_dir).resolve()
    state_root = resolve_state_root(project_dir, Path(args.state_home) if args.state_home else None)
    res = prune_backups(state_root / "backup", args.keep_days, apply=args.apply)
    mb = res["reclaimable_bytes"] / (1024 * 1024)
    mode = "Applied" if args.apply else "Dry-Run"
    print(f"[Prune {mode}] expired={len(res['deleted'])} kept={res['kept']} reclaimable={mb:.2f} MB")
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Global Auto-Swarm Workflow Operations")
    parser.add_argument("--project-dir", default=".", help="Target workspace directory (defaults to CWD)")
    parser.add_argument("--state-home", default="", help="Override state storage root (defaults to ~/.gemini/workflow_state)")
    sub = parser.add_subparsers(dest="command", required=True)

    p_bak = sub.add_parser("backup", help="Pre-action SHA-256 backup")
    p_bak.add_argument("--topic", required=True)
    p_bak.add_argument("files", nargs="+")
    p_bak.set_defaults(func=cmd_backup)

    p_rb = sub.add_parser("rollback", help="SHA-256 verified rollback")
    p_rb.add_argument("--backup", required=True)
    p_rb.add_argument("--apply", action="store_true")
    p_rb.set_defaults(func=cmd_rollback)

    p_diff = sub.add_parser("diff", help="Unified -U1 diff against latest backup")
    p_diff.add_argument("--output", default="")
    p_diff.set_defaults(func=cmd_diff)

    p_log = sub.add_parser("log-turn", help="Save rolling 15 checkpoint")
    p_log.add_argument("--title", required=True)
    p_log.add_argument("--summary", required=True)
    p_log.add_argument("--next", action="append")
    p_log.set_defaults(func=cmd_log_turn)

    p_ho = sub.add_parser("handoff", help="Create session handoff packet")
    p_ho.add_argument("--objective", required=True)
    p_ho.add_argument("--next", action="append")
    p_ho.set_defaults(func=cmd_handoff)

    p_st = sub.add_parser("status", help="Show O(1) project workflow status")
    p_st.set_defaults(func=cmd_status)

    p_pr = sub.add_parser("prune", help="Prune backups older than N days")
    p_pr.add_argument("--keep-days", type=int, default=BACKUP_RETENTION_DAYS)
    p_pr.add_argument("--apply", action="store_true")
    p_pr.set_defaults(func=cmd_prune)
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())

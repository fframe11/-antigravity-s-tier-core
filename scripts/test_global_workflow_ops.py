import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent / "global_workflow_ops.py"


class TestGlobalWorkflowOps(unittest.TestCase):
    def run_cli(self, project: Path, state: Path, *args: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [sys.executable, str(SCRIPT), "--project-dir", str(project), "--state-home", str(state), *args],
            capture_output=True,
            text=True,
            check=False,
        )

    def test_backup_diff_rollback_and_rolling_15(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            proj = root / "sample_proj"
            state = root / "state_home"
            proj.mkdir()
            target = proj / "app.py"
            target.write_text("print('v1')\n", encoding="utf-8")

            res = self.run_cli(proj, state, "backup", "--topic", "edit_app", "app.py", "new_file.py")
            self.assertEqual(res.returncode, 0, res.stderr)

            target.write_text("print('v2')\n", encoding="utf-8")
            (proj / "new_file.py").write_text("extra = True\n", encoding="utf-8")

            diff_res = self.run_cli(proj, state, "diff")
            self.assertEqual(diff_res.returncode, 0)
            self.assertIn("-print('v1')", diff_res.stdout)
            self.assertIn("+print('v2')", diff_res.stdout)

            # Find backup dir
            proj_state = next(state.iterdir())
            bak_dir = next((proj_state / "backup").iterdir())
            rb_res = self.run_cli(proj, state, "rollback", "--backup", bak_dir.name, "--apply")
            self.assertEqual(rb_res.returncode, 0, rb_res.stderr)
            self.assertEqual(target.read_text(encoding="utf-8"), "print('v1')\n")
            self.assertFalse((proj / "new_file.py").exists())

            for idx in range(18):
                lt = self.run_cli(proj, state, "log-turn", "--title", f"Turn {idx}", "--summary", f"Did {idx}")
                self.assertEqual(lt.returncode, 0, lt.stderr)
            snaps = list((proj_state / "ck" / "history").glob("context_*.json"))
            self.assertEqual(len(snaps), 15)

            ho = self.run_cli(proj, state, "handoff", "--objective", "Continue feature X", "--next", "Run tests")
            self.assertEqual(ho.returncode, 0, ho.stderr)
            ctx = json.loads((proj_state / "ck" / "context.json").read_text(encoding="utf-8"))
            self.assertEqual(ctx["status"], "HANDOFF_READY")

    def test_rollback_rejects_path_traversal_in_manifest(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            proj = root / "sample_proj"
            state = root / "state_home"
            proj.mkdir()
            (proj / "app.py").write_text("ok\n", encoding="utf-8")
            self.run_cli(proj, state, "backup", "--topic", "safe", "app.py")
            proj_state = next(state.iterdir())
            bak_dir = next((proj_state / "backup").iterdir())
            manifest_path = bak_dir / "manifest.json"
            manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
            manifest["entries"][0]["path"] = "../../outside.txt"
            manifest_path.write_text(json.dumps(manifest), encoding="utf-8")

            rb_res = self.run_cli(proj, state, "rollback", "--backup", bak_dir.name, "--apply")
            self.assertNotEqual(rb_res.returncode, 0)
            self.assertIn("Path escapes base directory", rb_res.stderr)


if __name__ == "__main__":
    unittest.main()

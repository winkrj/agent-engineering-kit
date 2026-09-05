"""Exercise packaging and installer ownership boundaries in disposable directories."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import tomllib
import unittest


REPO = Path(__file__).resolve().parents[1]
SKILLS = ("implement", "review", "bootstrap-project")


class PackageTests(unittest.TestCase):
    def test_manifest_payload_stays_inside_package(self):
        manifest = json.loads((REPO / ".codex-plugin/plugin.json").read_text())
        self.assertEqual(manifest["name"], "agent-engineering-kit")
        self.assertNotIn("mcpServers", manifest)
        self.assertNotIn("apps", manifest)
        # No unsupported claim that a plugin installs policy or sandboxed agents.
        self.assertNotIn("agents", manifest)
        payload = (REPO / manifest["skills"]).resolve()
        self.assertTrue(payload.is_relative_to(REPO))
        self.assertEqual({p.parent.name for p in payload.glob("*/SKILL.md")}, set(SKILLS))
        for name in SKILLS:
            content = (payload / name / "SKILL.md").read_text()
            self.assertTrue(content.startswith("---\n"))
            self.assertIn(f"name: {name}\n", content.split("---", 2)[1] + "\n")
        self.assertTrue((payload / "implement/../review/SKILL.md").is_file())

    def test_companion_agents_enforce_read_only_and_inherit_model(self):
        for name in ("explorer", "reviewer"):
            config = tomllib.loads((REPO / f".codex/agents/{name}.toml").read_text())
            self.assertEqual(config["sandbox_mode"], "read-only")
            self.assertNotIn("model", config)

    def test_unconfigured_project_verification_cannot_report_success(self):
        result = subprocess.run(["sh", str(REPO / "templates/project/verify.sh")],
                                text=True, capture_output=True)
        self.assertNotEqual(result.returncode, 0)


class InstallationTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="aek-test-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.codex = self.root / "codex"
        self.skills = self.root / "skills"
        self.agents = self.root / "agents"
        self.env = dict(os.environ, AEK_CODEX_HOME=str(self.codex),
                        AEK_SKILLS_HOME=str(self.skills), AEK_AGENTS_HOME=str(self.agents))
        # Doctor only probes command discovery. This fixture does not simulate runtime support.
        bin_dir = self.root / "bin"
        bin_dir.mkdir()
        stub = bin_dir / "codex"
        stub.write_text("#!/bin/sh\nexit 0\n")
        stub.chmod(0o755)
        self.env["PATH"] = str(bin_dir) + os.pathsep + self.env.get("PATH", "")

    def run_script(self, name, *args, ok=True):
        result = subprocess.run(["sh", str(REPO / "scripts" / name), *args],
                                env=self.env, text=True, capture_output=True)
        if ok:
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        else:
            self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
        return result

    def assert_support(self):
        self.assertEqual(os.readlink(self.codex / "AGENTS.md"), str(REPO / "global/AGENTS.md"))
        for name in ("explorer", "reviewer"):
            target = self.agents / f"{name}.toml"
            self.assertFalse(target.is_symlink())
            self.assertEqual(target.read_bytes(), (REPO / f".codex/agents/{name}.toml").read_bytes())

    def test_default_support_install_and_update_are_idempotent(self):
        for _ in range(2):
            self.run_script("install.sh")
            self.run_script("update.sh")
        self.assert_support()
        self.assertEqual(list(self.skills.iterdir()), [])
        self.run_script("doctor.sh")
        self.run_script("doctor.sh", "--legacy", ok=False)

    def test_legacy_is_explicit_and_survives_support_update(self):
        self.run_script("install.sh", "--legacy")
        self.run_script("update.sh", "--support-only")
        for name in SKILLS:
            self.assertEqual(os.readlink(self.skills / name), str(REPO / "skills" / name))
        self.run_script("doctor.sh", "--legacy")

    def test_install_conflict_preflight_has_no_partial_writes(self):
        self.agents.mkdir()
        occupied = self.agents / "reviewer.toml"
        occupied.write_text("user configuration\n")
        self.run_script("install.sh", ok=False)
        self.assertEqual(occupied.read_text(), "user configuration\n")
        self.assertFalse(self.codex.exists())
        self.assertFalse((self.agents / "explorer.toml").exists())

    def test_foreign_and_broken_links_are_preserved(self):
        self.codex.mkdir()
        target = self.codex / "AGENTS.md"
        for exists in (False, True):
            with self.subTest(existing_destination=exists):
                foreign = self.root / ("existing.md" if exists else "missing.md")
                if exists:
                    foreign.write_text("foreign\n")
                target.symlink_to(foreign)
                self.run_script("install.sh", ok=False)
                self.run_script("update.sh", ok=False)
                self.assertEqual(os.readlink(target), str(foreign))
                target.unlink()

    def test_support_install_does_not_touch_standalone_skill_conflicts(self):
        self.skills.mkdir()
        occupied = self.skills / "implement"
        occupied.write_text("unrelated skill\n")
        self.run_script("install.sh")
        self.run_script("update.sh")
        self.assertEqual(occupied.read_text(), "unrelated skill\n")
        self.run_script("install.sh", "--legacy", ok=False)
        self.run_script("update.sh", "--legacy", ok=False)
        self.assertEqual(occupied.read_text(), "unrelated skill\n")

    def test_invalid_arguments_fail_before_writing(self):
        for name in ("install.sh", "update.sh", "doctor.sh"):
            self.run_script(name, "--unknown", ok=False)
            self.run_script(name, "--legacy", "unexpected", ok=False)
        self.assertFalse(self.codex.exists())

    def test_legacy_agent_links_are_backed_up_as_regular_files(self):
        self.agents.mkdir()
        for name in ("reviewer", "explorer"):
            (self.agents / f"{name}.toml").symlink_to(REPO / f".codex/agents/{name}.toml")
        self.run_script("install.sh")
        self.assert_support()
        for name in ("reviewer", "explorer"):
            self.assertEqual(os.readlink(self.agents / ".aek-state" / f"{name}.legacy-link"),
                             str(REPO / f".codex/agents/{name}.toml"))
        self.run_script("install.sh")

    def test_user_edit_to_managed_agent_is_preserved(self):
        self.run_script("install.sh")
        target = self.agents / "reviewer.toml"
        edited = target.read_text() + "\n# local user edit\n"
        target.write_text(edited)
        self.run_script("install.sh", ok=False)
        self.run_script("update.sh", ok=False)
        self.run_script("doctor.sh", ok=False)
        self.assertEqual(target.read_text(), edited)

    def test_unchanged_managed_copy_accepts_source_update(self):
        source_repo = self.root / "source"
        shutil.copytree(REPO / ".codex/agents", source_repo / ".codex/agents")
        command = ["python3", str(REPO / "scripts/agent_files.py"), "sync", str(source_repo), str(self.agents)]
        subprocess.run(command, check=True, capture_output=True)
        source = source_repo / ".codex/agents/reviewer.toml"
        source.write_text(source.read_text() + "\n# source update\n")
        subprocess.run(command, check=True, capture_output=True)
        self.assertEqual((self.agents / "reviewer.toml").read_bytes(), source.read_bytes())

    def test_identical_unmanaged_agent_is_not_adopted(self):
        source_repo = self.root / "source"
        shutil.copytree(REPO / ".codex/agents", source_repo / ".codex/agents")
        shutil.copytree(source_repo / ".codex/agents", self.agents)
        original = (self.agents / "reviewer.toml").read_bytes()
        command = ["python3", str(REPO / "scripts/agent_files.py"), "sync", str(source_repo), str(self.agents)]
        self.assertNotEqual(subprocess.run(command, capture_output=True).returncode, 0)
        self.assertFalse((self.agents / ".aek-state").exists())
        source = source_repo / ".codex/agents/reviewer.toml"
        source.write_bytes(original + b"\n# source update\n")
        self.assertNotEqual(subprocess.run(command, capture_output=True).returncode, 0)
        self.assertEqual((self.agents / "reviewer.toml").read_bytes(), original)


if __name__ == "__main__":
    unittest.main()

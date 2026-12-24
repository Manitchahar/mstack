import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


class Install(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="mstack test ")
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        self.skills = self.home / ".claude/skills"
        self.skills.mkdir(parents=True)
        self.local = self.skills / "council"
        self.env = dict(os.environ, HOME=str(self.home), USERPROFILE=str(self.home))

    def run_installer(self, cmd, expected):
        result = subprocess.run(cmd, env=self.env, cwd=ROOT, text=True,
                                capture_output=True, timeout=45)
        self.assertEqual(result.returncode, expected, result.stdout + result.stderr)

    def check_conflict(self, cmd):
        self.local.mkdir()
        original = self.local / "local-only.md"
        original.write_text("user changes")
        self.run_installer(cmd, 1)
        self.assertEqual(original.read_text(), "user changes")
        self.assertFalse((self.local / "SKILL.md").exists())
        self.assertTrue((self.skills / "file-pr/SKILL.md").is_file())

    @unittest.skipUnless(os.name == "nt", "Windows")
    def test_windows(self):
        cmd = ["powershell.exe", "-NoProfile", "-File", "scripts/install.ps1"]
        self.run_installer(cmd, 0)
        self.run_installer(cmd, 0)
        self.assertTrue(self.local.samefile(ROOT / "skills/council"))

    @unittest.skipUnless(os.name == "nt", "Windows")
    def test_windows_conflicts(self):
        cmd = ["powershell.exe", "-NoProfile", "-File", "scripts/install.ps1"]
        self.check_conflict(cmd)
        self.run_installer(cmd + ["-Copy"], 1)
        self.assertEqual((self.local / "local-only.md").read_text(), "user changes")

    @unittest.skipUnless(os.name == "nt", "Windows")
    def test_windows_copy(self):
        cmd = ["powershell.exe", "-NoProfile", "-File", "scripts/install.ps1", "-Copy"]
        self.run_installer(cmd, 0)
        marker = self.local / "SKILL.md"
        marker.write_text("my customized copy")
        self.run_installer(cmd, 1)
        self.assertEqual(marker.read_text(), "my customized copy")
        self.assertFalse(list(self.skills.glob(".mstack-*")))

    @unittest.skipUnless(os.name == "nt", "Windows")
    def test_windows_antigravity_copies(self):
        t3_cfg = self.home / ".t3/userdata/providers/antigravity/acct1/config"
        t3_cfg.mkdir(parents=True)
        cmd = ["powershell.exe", "-NoProfile", "-File", "scripts/install.ps1"]
        self.run_installer(cmd, 0)
        self.run_installer(cmd, 0)
        for root in (self.home / ".gemini/config/skills", t3_cfg / "skills"):
            target = root / "file-pr"
            self.assertTrue((target / "SKILL.md").is_file())
            self.assertFalse(target.is_junction())
            self.assertFalse(target.is_symlink())

    @unittest.skipUnless(os.name == "nt", "Windows")
    def test_windows_update_backs_up_copies(self):
        cmd = ["powershell.exe", "-NoProfile", "-File", "scripts/install.ps1"]
        self.run_installer(cmd, 0)
        skill = self.home / ".gemini/config/skills/file-pr/SKILL.md"
        skill.write_text("old copy")
        self.run_installer(cmd, 1)
        self.assertEqual(skill.read_text(), "old copy")
        self.run_installer(cmd + ["-Update"], 0)
        self.assertEqual(skill.read_bytes(), (ROOT / "skills/file-pr/SKILL.md").read_bytes())
        saved = list((self.home / ".mstack-backup").glob("*/.gemini/config/skills/file-pr/SKILL.md"))
        self.assertEqual([p.read_text() for p in saved], ["old copy"])

    @unittest.skipUnless(os.name == "posix" and shutil.which("bash"), "Unix")
    def test_bash(self):
        cmd = ["bash", "scripts/install.sh"]
        foreign = self.home / "elsewhere"
        foreign.mkdir()
        (self.skills / "oss-hunt").symlink_to(foreign)
        broken = self.skills / "lab-check"
        broken.symlink_to(self.home / "missing")
        self.check_conflict(cmd)
        self.run_installer(cmd, 1)
        self.assertTrue((self.skills / "oss-hunt").samefile(foreign))
        self.assertTrue(broken.is_symlink())
        self.assertTrue((self.skills / "file-pr").samefile(ROOT / "skills/file-pr"))

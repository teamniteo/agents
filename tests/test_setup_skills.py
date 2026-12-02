import os
from pathlib import Path
import subprocess
import tempfile
import unittest


SOURCE = Path(__file__).resolve().parents[1]


class SetupSkillsTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.home = Path(self.temp.name) / "home"
        self.project = Path(self.temp.name) / "project with spaces"
        self.skills = self.project / ".agents/skills"
        self.skills.mkdir(parents=True)
        self.names = sorted(p.parent.name for p in (SOURCE / "skills").glob("*/SKILL.md"))

    def run_setup(self):
        subprocess.run(
            ["bash", str(SOURCE / "setup-skills.sh"), str(self.project)],
            env={**os.environ, "HOME": str(self.home)},
            check=True,
        )

    def install_global(self):
        target = self.home / ".agents/niteo/skills"
        target.mkdir(parents=True)
        skill = target / self.names[0]
        skill.mkdir()
        (skill / "SKILL.md").write_text("Global skill")

    def test_global_install_and_removal(self):
        self.run_setup()
        self.assertEqual(sorted(p.name for p in self.skills.iterdir()), self.names)
        self.install_global()
        self.run_setup()
        self.run_setup()
        self.assertEqual(list(self.skills.iterdir()), [])
        (self.home / ".agents/niteo").rename(self.home / ".agents/removed-niteo")
        self.run_setup()
        self.assertEqual(sorted(p.name for p in self.skills.iterdir()), self.names)

    def test_legacy_directory_link(self):
        self.skills.rmdir()
        self.skills.symlink_to(SOURCE / "skills")
        self.run_setup()
        self.assertFalse(self.skills.is_symlink())
        self.assertEqual(sorted(p.name for p in self.skills.iterdir()), self.names)

    def test_local_and_unmanaged_skills_survive(self):
        self.install_global()
        local = self.project / ".agents/skills-local" / self.names[0]
        local.mkdir(parents=True)
        (local / "SKILL.md").write_text("Project override")
        unmanaged = self.skills / self.names[1]
        unmanaged.mkdir()
        (unmanaged / "SKILL.md").write_text("Unmanaged skill")
        self.run_setup()
        self.assertEqual((self.skills / self.names[0]).resolve(), local)
        self.assertEqual((unmanaged / "SKILL.md").read_text(), "Unmanaged skill")


if __name__ == "__main__":
    unittest.main()

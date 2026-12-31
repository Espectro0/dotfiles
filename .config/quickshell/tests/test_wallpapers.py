import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent / "scripts"))
import wallpapers  # noqa: E402


def make(path):
    """Sample media. ffmpeg writes a plain name first: it treats % as a pattern."""
    ext = path.suffix.lower()
    plain = path.parent / ("sample" + ext)
    args = ["ffmpeg", "-v", "error", "-f", "lavfi", "-i", "color=red:s=64x36:d=1:r=5"]
    if ext in (".png", ".jpg"):
        args += ["-frames:v", "1", "-update", "1"]
    subprocess.run(args + [str(plain)], check=True)
    plain.rename(path)


class Base(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        root = Path(tmp.name)
        self.folder, self.cache = root / "walls", root / "cache"
        self.state = root / "state" / "current.json"
        self.folder.mkdir()

    def names(self):
        return [i["name"] for i in wallpapers.scan(self.folder, self.cache)]


class ScanTest(Base):
    def test_scan_kinds_and_order(self):
        for name in ("b.gif", "a.JPG", "c.mp4"):
            make(self.folder / name)
        (self.folder / "notas.txt").write_text("hola")
        items = wallpapers.scan(self.folder, self.cache)
        self.assertEqual([i["name"] for i in items], ["a.JPG", "b.gif", "c.mp4"])
        self.assertEqual([i["kind"] for i in items], ["image", "gif", "video"])
        self.assertTrue(all(Path(i["thumb"]).is_file() for i in items))

    def test_scan_special_names(self):
        path = self.folder / "mi fondo #1 100% 'x'.png"
        make(path)
        self.assertEqual([i["path"] for i in wallpapers.scan(self.folder, self.cache)], [str(path)])

    def test_scan_skips_corrupt(self):
        make(self.folder / "bien.png")
        (self.folder / "roto.png").write_text("esto no es una imagen")
        self.assertEqual(self.names(), ["bien.png"])

    def test_scan_missing_folder(self):
        self.assertEqual(wallpapers.scan(self.folder / "no", self.cache), [])


class CurrentTest(Base):
    def test_apply_writes_state_and_lock(self):
        make(self.folder / "a.png")
        make(self.folder / "b.mp4")
        wallpapers.apply(self.folder / "b.mp4", self.state, self.cache)
        self.assertEqual(wallpapers.current(self.folder, self.state, self.cache)["name"], "b.mp4")
        self.assertTrue((self.cache / "lock.png").is_file())

    def test_current_deleted_file_falls_back(self):
        make(self.folder / "a.png")
        make(self.folder / "b.png")
        wallpapers.apply(self.folder / "b.png", self.state, self.cache)
        (self.folder / "b.png").unlink()
        self.assertEqual(wallpapers.current(self.folder, self.state, self.cache)["name"], "a.png")

    def test_current_empty(self):
        self.assertIsNone(wallpapers.current(self.folder, self.state, self.cache))


class DisplayTest(Base):
    """What the desktop actually draws: Qt cannot open every file ffmpeg can."""

    def ffmpeg(self, lavfi, path):
        subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i", lavfi,
                        "-frames:v", "1", "-update", "1", str(path)], check=True)

    def size(self, path):
        out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=width,height",
                              "-of", "csv=p=0", str(path)], capture_output=True, text=True, check=True)
        return tuple(int(n) for n in out.stdout.strip().split(","))

    def test_webp_is_drawn_from_a_png(self):
        self.ffmpeg("color=red:s=64x36", self.folder / "a.webp")
        entry = wallpapers.apply(self.folder / "a.webp", self.state, self.cache)
        self.assertTrue(entry["display"].endswith(".png"))
        self.assertEqual(self.size(entry["display"]), (64, 36))

    def test_huge_image_is_capped(self):
        self.ffmpeg("color=red:s=8000x4000", self.folder / "a.jpg")
        entry = wallpapers.apply(self.folder / "a.jpg", self.state, self.cache)
        self.assertEqual(self.size(entry["display"]), (3840, 1920))

    def test_percent_d_name_keeps_its_own_picture(self):
        self.ffmpeg("color=red:s=64x36", self.folder / "n1.png")
        self.ffmpeg("color=red:s=32x18", self.folder / "tmp.png")
        (self.folder / "tmp.png").rename(self.folder / "n%d.png")
        entry = wallpapers.apply(self.folder / "n%d.png", self.state, self.cache)
        self.assertEqual(self.size(entry["display"]), (32, 18))

    def test_launcher_image_follows_the_wallpaper(self):
        self.ffmpeg("color=red:s=64x36", self.folder / "a.png")
        wallpapers.apply(self.folder / "a.png", self.state, self.cache)
        self.assertEqual(self.size(self.cache / "launcher.png"), (540, 690))
        (self.cache / "launcher.png").unlink()
        wallpapers.current(self.folder, self.state, self.cache)
        self.assertTrue((self.cache / "launcher.png").is_file())

    def test_current_restores_missing_display(self):
        self.ffmpeg("color=red:s=64x36", self.folder / "a.png")
        Path(wallpapers.apply(self.folder / "a.png", self.state, self.cache)["display"]).unlink()
        entry = wallpapers.current(self.folder, self.state, self.cache)
        self.assertTrue(Path(entry["display"]).is_file())


if __name__ == "__main__":
    unittest.main()

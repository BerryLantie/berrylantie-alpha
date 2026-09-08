from pathlib import Path
import tempfile
import unittest

from PIL import Image

import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from berry_skin_converter import convert_skin, normalize_skin, detect_model_type


class ConverterTests(unittest.TestCase):
    def test_modern_classic(self):
        with tempfile.TemporaryDirectory() as td:
            root = Path(td)
            skin = Image.new("RGBA", (64, 64), (120, 80, 200, 255))
            src = root / "classic.png"
            skin.save(src)
            result = convert_skin(src, root / "out", model="classic")
            self.assertTrue(result["obj"].exists())
            self.assertEqual(result["data"]["triangles"], 144)
            self.assertEqual(result["data"]["model_type"], "classic")

    def test_legacy_expands(self):
        skin = Image.new("RGBA", (64, 32), (80, 140, 90, 255))
        normalized, scale, legacy = normalize_skin(skin)
        self.assertEqual(normalized.size, (64, 64))
        self.assertEqual(scale, 1)
        self.assertTrue(legacy)

    def test_slim_detection(self):
        skin = Image.new("RGBA", (64, 64), (100, 100, 100, 255))
        px = skin.load()
        for x1, y1, x2, y2 in [(54, 20, 56, 32), (46, 52, 48, 64)]:
            for y in range(y1, y2):
                for x in range(x1, x2):
                    px[x, y] = (0, 0, 0, 0)
        self.assertEqual(detect_model_type(skin, 1), "slim")


if __name__ == "__main__":
    unittest.main()

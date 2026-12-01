from html.parser import HTMLParser
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
HTML_FILE = ROOT / "web" / "index.html"


class PageInspector(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = set()
        self.inputs = []
        self.text = []

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if "id" in attrs:
            self.ids.add(attrs["id"])
        if tag == "input":
            self.inputs.append(attrs)

    def handle_data(self, data):
        self.text.append(data)


class StaticSiteSmokeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = HTML_FILE.read_text(encoding="utf-8")
        cls.page = PageInspector()
        cls.page.feed(cls.source)
        cls.visible_text = " ".join(cls.page.text)

    def test_main_page_has_expected_sections(self):
        for element_id in ("projects", "security", "storage", "authBackdrop", "authForm"):
            with self.subTest(element_id=element_id):
                self.assertIn(element_id, self.page.ids)

    def test_email_and_password_inputs_exist(self):
        input_types = [item.get("type") for item in self.page.inputs]
        self.assertIn("email", input_types)
        self.assertGreaterEqual(input_types.count("password"), 2)

    def test_auth_is_not_misrepresented_as_live_without_configuration(self):
        self.assertIn("YOUR_PROJECT_REF", self.source)
        self.assertIn("演示模式", self.source)
        self.assertIn("不会创建账号或发送邮件", self.source)

    def test_no_obvious_private_key_material_is_committed(self):
        forbidden = ("-----BEGIN PRIVATE KEY-----", "SUPABASE_SERVICE_ROLE_KEY=", "TURNSTILE_SECRET_KEY=")
        for marker in forbidden:
            with self.subTest(marker=marker):
                self.assertNotIn(marker, self.source)

    def test_repository_license_is_declared(self):
        license_file = ROOT / "LICENSE"
        self.assertTrue(license_file.exists())
        license_text = license_file.read_text(encoding="utf-8")
        self.assertIn("SPDX-License-Identifier: AGPL-3.0-only", license_text)
        self.assertIn("gnu.org/licenses/agpl-3.0.html", license_text)

    def test_project_categories_are_present(self):
        for category in ("设计创意", "技术产品", "商业实践"):
            with self.subTest(category=category):
                self.assertIn(category, self.visible_text)


if __name__ == "__main__":
    unittest.main(verbosity=2)

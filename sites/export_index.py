"""Render the existing Jinja UI for a browser-local static build."""
import os
import sys
from html import escape
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
from qrg_web import app  # noqa: E402

response = app.test_client().get('/?lang=zh-CN')
if response.status_code != 200:
    raise SystemExit(f'Could not render QRG: HTTP {response.status_code}')
html = response.get_data(as_text=True)
default_content = os.environ.get('QRG_DEFAULT_CONTENT')
if default_content:
    placeholder = 'placeholder="https://example.com"'
    if html.count(placeholder) != 1:
        raise SystemExit('The QRG default content placeholder has changed.')
    html = html.replace(placeholder, f'placeholder="{escape(default_content)}"')

# Node reads this pipe as UTF-8 even when Windows configures a legacy console encoding.
sys.stdout.buffer.write(html.encode('utf-8'))

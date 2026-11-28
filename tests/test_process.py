import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1]))

import main
from fastapi.testclient import TestClient

client = TestClient(main.app)


def _stub_process_text(seen, marker="MARKER"):
    """Record the argument passed to process_text without invoking thulac."""

    def stub(text):
        seen["arg"] = text
        return marker

    return stub


def test_upload_file_uses_decoded_content(monkeypatch):
    seen = {}
    monkeypatch.setattr(main, "process_text", _stub_process_text(seen))

    response = client.post(
        "/process",
        files={"file": ("t.txt", "这是一个测试文本".encode("utf-8"), "text/plain")},
    )

    assert response.status_code == 200
    assert seen["arg"] == "这是一个测试文本"
    assert "MARKER" in response.text


def test_paste_text_unchanged(monkeypatch):
    seen = {}
    monkeypatch.setattr(main, "process_text", _stub_process_text(seen))

    response = client.post("/process", data={"text": "粘贴的文本"})

    assert response.status_code == 200
    assert seen["arg"] == "粘贴的文本"
    assert "MARKER" in response.text

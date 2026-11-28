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


def test_empty_file_returns_400():
    response = client.post("/process", files={"file": ("t.txt", b"", "text/plain")})

    assert response.status_code == 400
    assert "文件为空" in response.text


def test_non_utf8_file_returns_400():
    response = client.post("/process", files={"file": ("t.txt", b"\xff\xfe\x00\x41", "text/plain")})

    assert response.status_code == 400
    assert "文件不是有效的 UTF-8 编码" in response.text


def test_no_file_no_text_returns_400():
    response = client.post("/process")

    assert response.status_code == 400
    assert "未提供文件或文本" in response.text

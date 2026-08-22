from app.core.config import get_settings

settings = get_settings()

# Smallest possible valid 1x1 PNG.
PNG_BYTES = bytes.fromhex(
    "89504e470d0a1a0a0000000d49484452000000010000000108020000009077"
    "53de0000000c4944415478da6360606060000000050001a5f645400000000049454e44ae426082"
)


async def _create_task(client) -> dict:
    board = (await client.post("/boards", json={"name": "Board"})).json()
    column = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()
    return (
        await client.post(f"/boards/{board['id']}/tasks", json={"title": "T", "column_id": column["id"]})
    ).json()


def _uploaded_filename(url: str) -> str:
    return url.rsplit("/", 1)[-1]


async def test_upload_banner_sets_url_and_writes_file(client, seeded_user_id):
    task = await _create_task(client)
    resp = await client.post(
        f"/tasks/{task['id']}/banner",
        files={"file": ("banner.png", PNG_BYTES, "image/png")},
    )
    assert resp.status_code == 200
    url = resp.json()["banner_image_url"]
    assert url.startswith("/uploads/")
    assert (settings.uploads_path / _uploaded_filename(url)).is_file()

    (settings.uploads_path / _uploaded_filename(url)).unlink(missing_ok=True)


async def test_replacing_banner_deletes_old_file(client, seeded_user_id):
    task = await _create_task(client)
    first = await client.post(
        f"/tasks/{task['id']}/banner", files={"file": ("a.png", PNG_BYTES, "image/png")}
    )
    first_path = settings.uploads_path / _uploaded_filename(first.json()["banner_image_url"])
    assert first_path.is_file()

    second = await client.post(
        f"/tasks/{task['id']}/banner", files={"file": ("b.png", PNG_BYTES, "image/png")}
    )
    second_path = settings.uploads_path / _uploaded_filename(second.json()["banner_image_url"])

    assert not first_path.exists()
    assert second_path.is_file()
    second_path.unlink(missing_ok=True)


async def test_delete_banner_clears_url_and_removes_file(client, seeded_user_id):
    task = await _create_task(client)
    uploaded = await client.post(
        f"/tasks/{task['id']}/banner", files={"file": ("a.png", PNG_BYTES, "image/png")}
    )
    path = settings.uploads_path / _uploaded_filename(uploaded.json()["banner_image_url"])

    resp = await client.delete(f"/tasks/{task['id']}/banner")
    assert resp.status_code == 200
    assert resp.json()["banner_image_url"] is None
    assert not path.exists()


async def test_upload_rejects_wrong_content_type(client, seeded_user_id):
    task = await _create_task(client)
    resp = await client.post(
        f"/tasks/{task['id']}/banner",
        files={"file": ("notes.txt", b"not an image", "text/plain")},
    )
    assert resp.status_code == 415


async def test_upload_rejects_oversized_file(client, seeded_user_id, monkeypatch):
    monkeypatch.setattr(settings, "max_upload_size_bytes", 10)
    task = await _create_task(client)
    resp = await client.post(
        f"/tasks/{task['id']}/banner",
        files={"file": ("banner.png", PNG_BYTES, "image/png")},
    )
    assert resp.status_code == 413

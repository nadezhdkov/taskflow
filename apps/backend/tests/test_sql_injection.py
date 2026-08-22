import pytest

PAYLOADS = ["' OR '1'='1", "'; DROP TABLE tasks; --"]


@pytest.mark.parametrize("payload", PAYLOADS)
async def test_board_free_text_fields_reject_injection(client, seeded_user_id, payload):
    resp = await client.post("/boards", json={"name": payload, "description": payload})
    assert resp.status_code == 201
    body = resp.json()
    assert body["name"] == payload
    assert body["description"] == payload

    # The table must still exist and be queryable afterwards.
    follow_up = await client.get("/boards")
    assert follow_up.status_code == 200


@pytest.mark.parametrize("payload", PAYLOADS)
async def test_column_name_rejects_injection(client, seeded_user_id, payload):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    resp = await client.post(f"/boards/{board['id']}/columns", json={"name": payload})
    assert resp.status_code == 201
    assert resp.json()["name"] == payload

    follow_up = await client.get(f"/boards/{board['id']}/columns")
    assert follow_up.status_code == 200


@pytest.mark.parametrize("payload", PAYLOADS)
async def test_task_title_and_description_reject_injection(client, seeded_user_id, payload):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    col = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()

    resp = await client.post(
        f"/boards/{board['id']}/tasks",
        json={"title": payload, "description": payload, "column_id": col["id"]},
    )
    assert resp.status_code == 201
    body = resp.json()
    assert body["title"] == payload
    assert body["description"] == payload

    follow_up = await client.get(f"/boards/{board['id']}/tasks")
    assert follow_up.status_code == 200
    assert follow_up.json()["total"] == 1


@pytest.mark.parametrize("payload", PAYLOADS)
async def test_label_name_rejects_injection(client, seeded_user_id, payload):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    resp = await client.post(f"/boards/{board['id']}/labels", json={"name": payload, "color": "#000"})
    assert resp.status_code == 201
    assert resp.json()["name"] == payload

    follow_up = await client.get(f"/boards/{board['id']}/labels")
    assert follow_up.status_code == 200


@pytest.mark.parametrize("payload", PAYLOADS)
async def test_checklist_and_item_title_reject_injection(client, seeded_user_id, payload):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    col = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()
    task = (
        await client.post(f"/boards/{board['id']}/tasks", json={"title": "T", "column_id": col["id"]})
    ).json()

    checklist_resp = await client.post(f"/tasks/{task['id']}/checklists", json={"title": payload})
    assert checklist_resp.status_code == 201
    assert checklist_resp.json()["title"] == payload

    item_resp = await client.post(
        f"/checklists/{checklist_resp.json()['id']}/items", json={"title": payload}
    )
    assert item_resp.status_code == 201
    assert item_resp.json()["title"] == payload

    follow_up = await client.get(f"/tasks/{task['id']}/checklists")
    assert follow_up.status_code == 200


@pytest.mark.parametrize("payload", PAYLOADS)
async def test_register_name_rejects_injection(authed_client, payload):
    resp = await authed_client.post(
        "/auth/register", json={"email": "injection@example.com", "password": "correct-horse", "name": payload}
    )
    assert resp.status_code == 201
    assert resp.json()["user"]["name"] == payload

    follow_up = await authed_client.get(
        "/auth/me", headers={"Authorization": f"Bearer {resp.json()['access_token']}"}
    )
    assert follow_up.status_code == 200


@pytest.mark.parametrize("payload", PAYLOADS)
async def test_comment_body_rejects_injection(client, seeded_user_id, payload):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    col = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()
    task = (
        await client.post(f"/boards/{board['id']}/tasks", json={"title": "T", "column_id": col["id"]})
    ).json()

    resp = await client.post(f"/tasks/{task['id']}/comments", json={"body": payload})
    assert resp.status_code == 201
    assert resp.json()["body"] == payload

    follow_up = await client.get(f"/tasks/{task['id']}/comments")
    assert follow_up.status_code == 200

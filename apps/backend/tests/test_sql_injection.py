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

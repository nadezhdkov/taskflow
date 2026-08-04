import uuid


async def test_create_and_get_board(client, seeded_user_id):
    resp = await client.post("/boards", json={"name": "TaskFlow", "description": "Projeto pessoal"})
    assert resp.status_code == 201
    body = resp.json()
    assert body["name"] == "TaskFlow"
    assert body["owner_id"] == str(seeded_user_id)

    get_resp = await client.get(f"/boards/{body['id']}")
    assert get_resp.status_code == 200
    assert get_resp.json()["id"] == body["id"]


async def test_list_boards(client, seeded_user_id):
    await client.post("/boards", json={"name": "A"})
    await client.post("/boards", json={"name": "B"})
    resp = await client.get("/boards")
    assert resp.status_code == 200
    names = {b["name"] for b in resp.json()}
    assert {"A", "B"} <= names


async def test_update_board(client, seeded_user_id):
    create = await client.post("/boards", json={"name": "Old"})
    board_id = create.json()["id"]
    resp = await client.patch(f"/boards/{board_id}", json={"name": "New"})
    assert resp.status_code == 200
    assert resp.json()["name"] == "New"


async def test_delete_board(client, seeded_user_id):
    create = await client.post("/boards", json={"name": "ToDelete"})
    board_id = create.json()["id"]
    resp = await client.delete(f"/boards/{board_id}")
    assert resp.status_code == 204
    assert (await client.get(f"/boards/{board_id}")).status_code == 404


async def test_get_nonexistent_board_returns_404(client, seeded_user_id):
    resp = await client.get(f"/boards/{uuid.uuid4()}")
    assert resp.status_code == 404


async def test_create_board_missing_name_fails_validation(client, seeded_user_id):
    resp = await client.post("/boards", json={"description": "no name"})
    assert resp.status_code == 422


async def test_create_board_name_too_long_fails_validation(client, seeded_user_id):
    resp = await client.post("/boards", json={"name": "x" * 200})
    assert resp.status_code == 422

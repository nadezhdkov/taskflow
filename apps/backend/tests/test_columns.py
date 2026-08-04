async def _create_board(client) -> str:
    resp = await client.post("/boards", json={"name": "Board"})
    return resp.json()["id"]


async def test_create_and_list_columns(client, seeded_user_id):
    board_id = await _create_board(client)
    resp = await client.post(f"/boards/{board_id}/columns", json={"name": "Backlog"})
    assert resp.status_code == 201
    assert resp.json()["position"] == 1.0

    resp2 = await client.post(f"/boards/{board_id}/columns", json={"name": "A Fazer"})
    assert resp2.json()["position"] == 2.0

    listed = await client.get(f"/boards/{board_id}/columns")
    assert [c["name"] for c in listed.json()] == ["Backlog", "A Fazer"]


async def test_update_and_delete_column(client, seeded_user_id):
    board_id = await _create_board(client)
    col = (await client.post(f"/boards/{board_id}/columns", json={"name": "Old"})).json()

    upd = await client.patch(f"/columns/{col['id']}", json={"name": "New"})
    assert upd.status_code == 200
    assert upd.json()["name"] == "New"

    delete = await client.delete(f"/columns/{col['id']}")
    assert delete.status_code == 204

    listed = await client.get(f"/boards/{board_id}/columns")
    assert listed.json() == []

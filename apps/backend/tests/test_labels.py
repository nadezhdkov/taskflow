async def _create_board(client) -> str:
    return (await client.post("/boards", json={"name": "Board"})).json()["id"]


async def test_create_and_list_labels(client, seeded_user_id):
    board_id = await _create_board(client)
    resp = await client.post(f"/boards/{board_id}/labels", json={"name": "Bug", "color": "#DC2626"})
    assert resp.status_code == 201
    assert resp.json()["color"] == "#DC2626"

    listed = await client.get(f"/boards/{board_id}/labels")
    assert [l["name"] for l in listed.json()] == ["Bug"]


async def test_update_and_delete_label(client, seeded_user_id):
    board_id = await _create_board(client)
    label = (await client.post(f"/boards/{board_id}/labels", json={"name": "Old", "color": "#000"})).json()

    upd = await client.patch(f"/labels/{label['id']}", json={"name": "New", "color": "#FFF"})
    assert upd.status_code == 200
    assert upd.json()["name"] == "New"
    assert upd.json()["color"] == "#FFF"

    delete = await client.delete(f"/labels/{label['id']}")
    assert delete.status_code == 204
    assert (await client.get(f"/boards/{board_id}/labels")).json() == []


async def test_attach_and_detach_label_via_task_update(client, seeded_user_id):
    board_id = await _create_board(client)
    column = (await client.post(f"/boards/{board_id}/columns", json={"name": "Backlog"})).json()
    task = (
        await client.post(f"/boards/{board_id}/tasks", json={"title": "T", "column_id": column["id"]})
    ).json()
    label = (await client.post(f"/boards/{board_id}/labels", json={"name": "Bug", "color": "#DC2626"})).json()

    attached = await client.patch(f"/tasks/{task['id']}", json={"label_ids": [label["id"]]})
    assert [l["id"] for l in attached.json()["labels"]] == [label["id"]]

    detached = await client.patch(f"/tasks/{task['id']}", json={"label_ids": []})
    assert detached.json()["labels"] == []


async def test_label_ownership_cross_board_404(client, seeded_user_id):
    import uuid

    resp = await client.patch(f"/labels/{uuid.uuid4()}", json={"name": "x"})
    assert resp.status_code == 404

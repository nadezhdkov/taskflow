async def test_move_task_with_explicit_fractional_position(client, seeded_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    col = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()

    t1 = (await client.post(f"/boards/{board['id']}/tasks", json={"title": "1", "column_id": col["id"]})).json()
    t2 = (await client.post(f"/boards/{board['id']}/tasks", json={"title": "2", "column_id": col["id"]})).json()
    assert t1["position"] == 1.0
    assert t2["position"] == 2.0

    # A third task inserted between the two existing ones via the midpoint
    # the client is expected to compute from the neighbors' positions.
    t3 = (
        await client.post(
            f"/boards/{board['id']}/tasks",
            json={"title": "3", "column_id": col["id"], "position": (t1["position"] + t2["position"]) / 2},
        )
    ).json()
    assert t3["position"] == 1.5

    listed = await client.get(f"/boards/{board['id']}/tasks")
    ordered_titles = [item["title"] for item in listed.json()["items"]]
    assert ordered_titles == ["1", "3", "2"]


async def test_move_task_to_new_column_defaults_to_end(client, seeded_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    col_a = (await client.post(f"/boards/{board['id']}/columns", json={"name": "A"})).json()
    col_b = (await client.post(f"/boards/{board['id']}/columns", json={"name": "B"})).json()

    await client.post(f"/boards/{board['id']}/tasks", json={"title": "existing", "column_id": col_b["id"]})
    task = (
        await client.post(f"/boards/{board['id']}/tasks", json={"title": "moved", "column_id": col_a["id"]})
    ).json()

    resp = await client.patch(f"/tasks/{task['id']}", json={"column_id": col_b["id"]})
    assert resp.status_code == 200
    body = resp.json()
    assert body["column_id"] == col_b["id"]
    assert body["position"] == 2.0

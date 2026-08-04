async def test_invalid_sort_by_is_rejected(client, seeded_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    resp = await client.get(f"/boards/{board['id']}/tasks?sort_by=title;DROP TABLE tasks;--")
    assert resp.status_code == 422


async def test_valid_sort_by_is_accepted(client, seeded_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    resp = await client.get(f"/boards/{board['id']}/tasks?sort_by=due_date&sort_dir=desc")
    assert resp.status_code == 200

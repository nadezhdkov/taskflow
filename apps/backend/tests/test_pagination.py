async def test_task_listing_is_paginated(client, seeded_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    col = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()

    for i in range(5):
        await client.post(f"/boards/{board['id']}/tasks", json={"title": f"task-{i}", "column_id": col["id"]})

    page1 = await client.get(f"/boards/{board['id']}/tasks?page=1&page_size=2")
    body1 = page1.json()
    assert body1["total"] == 5
    assert len(body1["items"]) == 2
    assert body1["page"] == 1

    page3 = await client.get(f"/boards/{board['id']}/tasks?page=3&page_size=2")
    assert len(page3.json()["items"]) == 1

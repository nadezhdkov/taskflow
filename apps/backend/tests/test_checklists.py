import uuid


async def _create_task(client) -> dict:
    board = (await client.post("/boards", json={"name": "Board"})).json()
    column = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()
    return (
        await client.post(f"/boards/{board['id']}/tasks", json={"title": "T", "column_id": column["id"]})
    ).json()


async def test_create_checklist_with_items(client, seeded_user_id):
    task = await _create_task(client)
    checklist = (
        await client.post(f"/tasks/{task['id']}/checklists", json={"title": "Correções"})
    ).json()
    assert checklist["items"] == []

    item1 = await client.post(f"/checklists/{checklist['id']}/items", json={"title": "Item 1"})
    item2 = await client.post(f"/checklists/{checklist['id']}/items", json={"title": "Item 2"})
    assert item1.json()["position"] == 1.0
    assert item2.json()["position"] == 2.0

    listed = await client.get(f"/tasks/{task['id']}/checklists")
    assert len(listed.json()[0]["items"]) == 2


async def test_toggle_item_done(client, seeded_user_id):
    task = await _create_task(client)
    checklist = (await client.post(f"/tasks/{task['id']}/checklists", json={"title": "C"})).json()
    item = (await client.post(f"/checklists/{checklist['id']}/items", json={"title": "Item"})).json()

    done = await client.patch(f"/checklist-items/{item['id']}", json={"done": True})
    assert done.json()["done"] is True

    reopened = await client.patch(f"/checklist-items/{item['id']}", json={"done": False})
    assert reopened.json()["done"] is False


async def test_delete_checklist_and_item(client, seeded_user_id):
    task = await _create_task(client)
    checklist = (await client.post(f"/tasks/{task['id']}/checklists", json={"title": "C"})).json()
    item = (await client.post(f"/checklists/{checklist['id']}/items", json={"title": "Item"})).json()

    del_item = await client.delete(f"/checklist-items/{item['id']}")
    assert del_item.status_code == 204

    del_checklist = await client.delete(f"/checklists/{checklist['id']}")
    assert del_checklist.status_code == 204

    assert (await client.get(f"/tasks/{task['id']}/checklists")).json() == []


async def test_multiple_named_checklists_per_task(client, seeded_user_id):
    task = await _create_task(client)
    await client.post(f"/tasks/{task['id']}/checklists", json={"title": "Correções"})
    await client.post(f"/tasks/{task['id']}/checklists", json={"title": "QA"})

    listed = await client.get(f"/tasks/{task['id']}/checklists")
    assert [c["title"] for c in listed.json()] == ["Correções", "QA"]


async def test_checklist_ownership_cross_task_404(client, seeded_user_id):
    resp = await client.patch(f"/checklists/{uuid.uuid4()}", json={"title": "x"})
    assert resp.status_code == 404


async def test_checklist_item_ownership_404(client, seeded_user_id):
    resp = await client.patch(f"/checklist-items/{uuid.uuid4()}", json={"done": True})
    assert resp.status_code == 404

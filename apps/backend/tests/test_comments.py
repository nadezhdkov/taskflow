import uuid


async def _create_task(client) -> dict:
    board = (await client.post("/boards", json={"name": "Board"})).json()
    column = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()
    return (
        await client.post(f"/boards/{board['id']}/tasks", json={"title": "T", "column_id": column["id"]})
    ).json()


async def test_create_and_list_comments(client, seeded_user_id):
    task = await _create_task(client)
    resp = await client.post(f"/tasks/{task['id']}/comments", json={"body": "Primeiro comentário"})
    assert resp.status_code == 201
    assert resp.json()["author"]["id"] == str(seeded_user_id)

    listed = await client.get(f"/tasks/{task['id']}/comments")
    assert len(listed.json()) == 1


async def test_edit_comment(client, seeded_user_id):
    task = await _create_task(client)
    comment = (await client.post(f"/tasks/{task['id']}/comments", json={"body": "Original"})).json()

    edited = await client.patch(f"/comments/{comment['id']}", json={"body": "Editado"})
    assert edited.json()["body"] == "Editado"
    assert edited.json()["updated_at"] != edited.json()["created_at"]


async def test_delete_comment(client, seeded_user_id):
    task = await _create_task(client)
    comment = (await client.post(f"/tasks/{task['id']}/comments", json={"body": "x"})).json()

    resp = await client.delete(f"/comments/{comment['id']}")
    assert resp.status_code == 204
    assert (await client.get(f"/tasks/{task['id']}/comments")).json() == []


async def test_comment_ownership_404(client, seeded_user_id):
    resp = await client.patch(f"/comments/{uuid.uuid4()}", json={"body": "x"})
    assert resp.status_code == 404

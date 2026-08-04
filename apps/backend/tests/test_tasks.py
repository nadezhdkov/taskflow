async def _create_board_and_column(client) -> tuple[str, str]:
    board = (await client.post("/boards", json={"name": "Board"})).json()
    column = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()
    return board["id"], column["id"]


async def test_create_task(client, seeded_user_id):
    board_id, column_id = await _create_board_and_column(client)
    resp = await client.post(
        f"/boards/{board_id}/tasks",
        json={"title": "Setup Docker", "priority": "alta", "column_id": column_id},
    )
    assert resp.status_code == 201
    body = resp.json()
    assert body["title"] == "Setup Docker"
    assert body["priority"] == "alta"
    assert body["completed_at"] is None


async def test_edit_task_full_fields(client, seeded_user_id):
    board_id, column_id = await _create_board_and_column(client)
    task = (
        await client.post(
            f"/boards/{board_id}/tasks", json={"title": "Old title", "column_id": column_id}
        )
    ).json()

    resp = await client.patch(
        f"/tasks/{task['id']}",
        json={
            "title": "New title",
            "description": "Detalhes",
            "priority": "urgente",
            "due_date": "2026-12-31",
        },
    )
    assert resp.status_code == 200
    body = resp.json()
    assert body["title"] == "New title"
    assert body["description"] == "Detalhes"
    assert body["priority"] == "urgente"
    assert body["due_date"] == "2026-12-31"


async def test_complete_and_reopen_task(client, seeded_user_id):
    board_id, column_id = await _create_board_and_column(client)
    task = (
        await client.post(f"/boards/{board_id}/tasks", json={"title": "T", "column_id": column_id})
    ).json()

    completed = await client.patch(f"/tasks/{task['id']}", json={"completed": True})
    assert completed.json()["completed_at"] is not None

    reopened = await client.patch(f"/tasks/{task['id']}", json={"completed": False})
    assert reopened.json()["completed_at"] is None


async def test_delete_task(client, seeded_user_id):
    board_id, column_id = await _create_board_and_column(client)
    task = (
        await client.post(f"/boards/{board_id}/tasks", json={"title": "T", "column_id": column_id})
    ).json()
    resp = await client.delete(f"/tasks/{task['id']}")
    assert resp.status_code == 204
    assert (await client.get(f"/tasks/{task['id']}")).status_code == 404


async def test_task_title_too_long_fails_validation(client, seeded_user_id):
    board_id, column_id = await _create_board_and_column(client)
    resp = await client.post(
        f"/boards/{board_id}/tasks", json={"title": "x" * 300, "column_id": column_id}
    )
    assert resp.status_code == 422

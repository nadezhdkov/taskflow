from datetime import date, timedelta


async def _create_task(client, board_id, column_id, due_date: str | None, assignee_id=None) -> dict:
    payload = {"title": "T", "column_id": column_id}
    if due_date:
        payload["due_date"] = due_date
    if assignee_id:
        payload["assignee_id"] = str(assignee_id)
    return (await client.post(f"/boards/{board_id}/tasks", json=payload)).json()


async def test_today_overdue_upcoming(client, seeded_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    column = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()

    today = date.today()
    yesterday = today - timedelta(days=1)
    tomorrow = today + timedelta(days=1)

    today_task = await _create_task(client, board["id"], column["id"], today.isoformat(), seeded_user_id)
    overdue_task = await _create_task(client, board["id"], column["id"], yesterday.isoformat(), seeded_user_id)
    upcoming_task = await _create_task(client, board["id"], column["id"], tomorrow.isoformat(), seeded_user_id)

    today_resp = await client.get("/tasks/today")
    assert {t["id"] for t in today_resp.json()} == {today_task["id"]}

    overdue_resp = await client.get("/tasks/overdue")
    assert {t["id"] for t in overdue_resp.json()} == {overdue_task["id"]}

    upcoming_resp = await client.get("/tasks/upcoming")
    assert {t["id"] for t in upcoming_resp.json()} == {upcoming_task["id"]}


async def test_completed_overdue_task_excluded(client, seeded_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    column = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()
    yesterday = (date.today() - timedelta(days=1)).isoformat()

    task = await _create_task(client, board["id"], column["id"], yesterday, seeded_user_id)
    await client.patch(f"/tasks/{task['id']}", json={"completed": True})

    overdue_resp = await client.get("/tasks/overdue")
    assert task["id"] not in {t["id"] for t in overdue_resp.json()}


async def test_unassigned_task_not_in_daily_view(client, seeded_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    column = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()

    await _create_task(client, board["id"], column["id"], date.today().isoformat())

    today_resp = await client.get("/tasks/today")
    assert today_resp.json() == []

from app.api.deps import get_current_user_id
from app.main import app


def _act_as(user_id) -> None:
    app.dependency_overrides[get_current_user_id] = lambda: user_id


async def test_invite_accept_and_editor_can_move_task(client, seeded_user_id, second_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()

    invite = await client.post(
        f"/boards/{board['id']}/invites", json={"email": "colleague@taskflow.dev", "role": "editor"}
    )
    assert invite.status_code == 201
    invite_id = invite.json()["id"]

    _act_as(second_user_id)
    try:
        pending = await client.get("/invites")
        assert [i["id"] for i in pending.json()] == [invite_id]

        accept = await client.post(f"/invites/{invite_id}/accept")
        assert accept.status_code == 200
        assert accept.json()["status"] == "accepted"

        # Editor consegue criar coluna/tarefa e mover a tarefa.
        column = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()
        task = (
            await client.post(f"/boards/{board['id']}/tasks", json={"title": "T", "column_id": column["id"]})
        ).json()
        moved = await client.patch(f"/tasks/{task['id']}", json={"position": 5})
        assert moved.status_code == 200
    finally:
        _act_as(seeded_user_id)


async def test_viewer_cannot_write(client, seeded_user_id, second_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    invite = (
        await client.post(f"/boards/{board['id']}/invites", json={"email": "colleague@taskflow.dev", "role": "viewer"})
    ).json()

    _act_as(second_user_id)
    try:
        await client.post(f"/invites/{invite['id']}/accept")

        # Viewer enxerga o board...
        get_resp = await client.get(f"/boards/{board['id']}")
        assert get_resp.status_code == 200

        # ...mas não pode criar coluna.
        create_resp = await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})
        assert create_resp.status_code == 404
    finally:
        _act_as(seeded_user_id)


async def test_non_member_gets_404(client, seeded_user_id, second_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()

    _act_as(second_user_id)
    try:
        resp = await client.get(f"/boards/{board['id']}")
        assert resp.status_code == 404
    finally:
        _act_as(seeded_user_id)


async def test_invite_unknown_email_is_404(client, seeded_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    resp = await client.post(f"/boards/{board['id']}/invites", json={"email": "nobody@nowhere.dev", "role": "editor"})
    assert resp.status_code == 404


async def test_owner_cannot_be_removed_or_demoted(client, seeded_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()

    demote = await client.patch(f"/boards/{board['id']}/members/{seeded_user_id}", json={"role": "viewer"})
    assert demote.status_code == 409

    remove = await client.delete(f"/boards/{board['id']}/members/{seeded_user_id}")
    assert remove.status_code == 409


async def test_task_assignee_must_be_board_member(client, seeded_user_id, second_user_id):
    board = (await client.post("/boards", json={"name": "Board"})).json()
    column = (await client.post(f"/boards/{board['id']}/columns", json={"name": "Backlog"})).json()

    resp = await client.post(
        f"/boards/{board['id']}/tasks",
        json={"title": "T", "column_id": column["id"], "assignee_id": str(second_user_id)},
    )
    assert resp.status_code == 422

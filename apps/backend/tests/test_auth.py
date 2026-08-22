async def _register(client, email="user@example.com", password="correct-horse", name="User"):
    return await client.post("/auth/register", json={"email": email, "password": password, "name": name})


async def test_register_returns_tokens_and_user(authed_client):
    resp = await _register(authed_client)
    assert resp.status_code == 201
    data = resp.json()
    assert data["access_token"]
    assert data["refresh_token"]
    assert data["user"]["email"] == "user@example.com"
    assert data["user"]["name"] == "User"


async def test_register_duplicate_email_conflicts(authed_client):
    await _register(authed_client)
    resp = await _register(authed_client)
    assert resp.status_code == 409


async def test_login_wrong_password_is_unauthorized(authed_client):
    await _register(authed_client)
    resp = await authed_client.post("/auth/login", json={"email": "user@example.com", "password": "wrong"})
    assert resp.status_code == 401


async def test_login_success_and_me(authed_client):
    await _register(authed_client)
    login = await authed_client.post(
        "/auth/login", json={"email": "user@example.com", "password": "correct-horse"}
    )
    assert login.status_code == 200
    access_token = login.json()["access_token"]

    me = await authed_client.get("/auth/me", headers={"Authorization": f"Bearer {access_token}"})
    assert me.status_code == 200
    assert me.json()["email"] == "user@example.com"


async def test_me_without_token_is_unauthorized(authed_client):
    resp = await authed_client.get("/auth/me")
    assert resp.status_code in (401, 403)


async def test_refresh_rotates_token(authed_client):
    register = await _register(authed_client)
    old_refresh = register.json()["refresh_token"]

    refreshed = await authed_client.post("/auth/refresh", json={"refresh_token": old_refresh})
    assert refreshed.status_code == 200
    new_refresh = refreshed.json()["refresh_token"]
    assert new_refresh != old_refresh


async def test_reusing_rotated_refresh_token_revokes_the_whole_family(authed_client):
    register = await _register(authed_client)
    token_v1 = register.json()["refresh_token"]

    refreshed = await authed_client.post("/auth/refresh", json={"refresh_token": token_v1})
    token_v2 = refreshed.json()["refresh_token"]

    # Reusing the already-rotated v1 token looks like a stolen token — the
    # whole family (including the still-fresh v2) must be revoked.
    reuse = await authed_client.post("/auth/refresh", json={"refresh_token": token_v1})
    assert reuse.status_code == 401

    blocked = await authed_client.post("/auth/refresh", json={"refresh_token": token_v2})
    assert blocked.status_code == 401


async def test_logout_revokes_refresh_token(authed_client):
    register = await _register(authed_client)
    refresh_token = register.json()["refresh_token"]

    logout = await authed_client.post("/auth/logout", json={"refresh_token": refresh_token})
    assert logout.status_code == 204

    refreshed = await authed_client.post("/auth/refresh", json={"refresh_token": refresh_token})
    assert refreshed.status_code == 401


async def test_update_me_changes_display_name(authed_client):
    register = await _register(authed_client)
    access_token = register.json()["access_token"]
    headers = {"Authorization": f"Bearer {access_token}"}

    resp = await authed_client.patch("/auth/me", json={"name": "Novo Nome"}, headers=headers)
    assert resp.status_code == 200
    assert resp.json()["name"] == "Novo Nome"

    me = await authed_client.get("/auth/me", headers=headers)
    assert me.json()["name"] == "Novo Nome"


async def test_login_rate_limited_after_repeated_failures(authed_client):
    await _register(authed_client)
    statuses = []
    for _ in range(6):
        resp = await authed_client.post(
            "/auth/login", json={"email": "user@example.com", "password": "wrong"}
        )
        statuses.append(resp.status_code)
    assert 429 in statuses

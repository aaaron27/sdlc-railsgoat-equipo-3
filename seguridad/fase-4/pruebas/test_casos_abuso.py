"""Pruebas escritas desde los casos de abuso (fase 4).

Reglas:
* Cada prueba lleva @pytest.mark.caso_abuso(N), donde N es el número del issue
  del caso de abuso del que sale.
* La prueba afirma el comportamiento seguro, el «Entonces» del requerimiento.
  Por eso falla mientras la app siga vulnerable: rojo esperado en la fase 4.
* Cuando el equipo corrige la debilidad (fase 5), la prueba suma
  @pytest.mark.corregida y el gate del release exige que pase.

Ejecución local, con la app levantada (bash lab/app.sh levantar):
    pytest seguridad/fase-4/pruebas -v
"""

import pytest, re

def _csrf_token(html):
    match = re.search(
        r'name=["\'](?:authenticity_token|csrf-token)["\']\s+(?:type=["\']hidden["\']\s+)?(?:value|content)=["\']([^"\']+)["\']',
        html,
    )
    if not match:
        match = re.search(
            r'<meta\s+name=["\']csrf-token["\']\s+content=["\']([^"\']+)["\']',
            html,
        )
    return match.group(1) if match else None

def _iniciar_sesion(sesion, app_url, email, password):
    login_page = sesion.get(f"{app_url}/login", timeout=10)
    data = {"email": email, "password": password}
    token = _csrf_token(login_page.text)
    if token:
        data["authenticity_token"] = token
    resp = sesion.post(
        f"{app_url}/sessions",
        data=data,
        allow_redirects=False,
        timeout=10,
    )
    assert resp.status_code in (302, 303), f"Fallo al iniciar sesión con {email}: {resp.status_code}"

@pytest.mark.corregida
@pytest.mark.caso_abuso(4)
def test_idor_work_info_otro_usuario(app_url, sesion):
    """Dado un usuario autenticado (john, id=3), Cuando solicita GET /users/4/work_info
    de otro usuario (james, id=4), Entonces la app debe denegar el acceso y no exponer su SSN.
    """
    _iniciar_sesion(sesion, app_url, "john@metacorp.com", "yankeessuck")

    resp = sesion.get(
        f"{app_url}/users/4/work_info",
        allow_redirects=False,
        timeout=10,
    )

    assert resp.status_code in (302, 401, 403, 404)
    assert "333-33-3333" not in resp.text

@pytest.mark.corregida
@pytest.mark.caso_abuso(6)
def test_rate_limiting_login(app_url, sesion):
    """Dado un visitante anónimo en /sessions, Cuando envía múltiples intentos seguidos
    de inicio de sesión fallidos, Entonces la app debe limitar la tasa de peticiones (429).
    """
    login_page = sesion.get(f"{app_url}/login", timeout=10)
    token = _csrf_token(login_page.text)
    codigos = []

    for _ in range(25):
        data = {"email": "ken@metacorp.com", "password": "clave_incorrecta"}
        if token:
            data["authenticity_token"] = token
        resp = sesion.post(
            f"{app_url}/sessions",
            data=data,
            allow_redirects=False,
            timeout=10,
        )
        codigos.append(resp.status_code)

    assert 429 in codigos

@pytest.mark.corregida
@pytest.mark.caso_abuso(8)
def test_escalada_admin_get_all_users(app_url, sesion):
    """Dado un usuario registrado sin privilegios de administrador (john, id=3),
    Cuando solicita GET /admin/1/get_all_users, Entonces la app debe denegar el acceso administrativo.
    """
    _iniciar_sesion(sesion, app_url, "john@metacorp.com", "yankeessuck")

    resp = sesion.get(
        f"{app_url}/admin/1/get_all_users",
        allow_redirects=False,
        timeout=10,
    )

    assert resp.status_code in (302, 401, 403, 404)
    assert "admin@metacorp.com" not in resp.text

@pytest.mark.corregida
@pytest.mark.caso_abuso(7)
def test_idor_modificacion_otro_usuario(app_url, sesion):
    """Dado un usuario autenticado (john, id=3), Cuando envía PATCH /users/4.json
    con user[id]=4, Entonces la app debe rechazar la modificación sobre otra cuenta.
    """
    _iniciar_sesion(sesion, app_url, "john@metacorp.com", "yankeessuck")
    settings_page = sesion.get(f"{app_url}/users/3/account_settings", timeout=10)
    headers = {"Accept": "application/json"}
    token = _csrf_token(settings_page.text)
    if token:
        headers["X-CSRF-Token"] = token

    resp = sesion.patch(
        f"{app_url}/users/4.json",
        data={
            "user[id]": "4",
            "user[first_name]": "James",
        },
        headers=headers,
        allow_redirects=False,
        timeout=10,
    )

    assert resp.status_code in (302, 401, 403, 404)

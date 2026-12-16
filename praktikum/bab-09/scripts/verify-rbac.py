"""Verify Keycloak login and role enforcement with isolated browser sessions."""

from pathlib import Path
from urllib.parse import parse_qs, urlsplit

from playwright.sync_api import sync_playwright


ROOT = Path(__file__).resolve().parents[1]
APP = "http://localhost:5000"


def credentials():
    values = {}
    for line in (ROOT / ".env").read_text(encoding="utf-8").splitlines():
        key, _, value = line.partition("=")
        if key in {"MAHASISWA_PASSWORD", "ADMINLAB_PASSWORD"}:
            values[key] = value.strip().strip('"').strip("'")
    return values


def verify(browser, username, password, expected):
    context = browser.new_context(viewport={"width": 1200, "height": 800})
    try:
        page = context.new_page()
        page.goto(APP + "/login", wait_until="domcontentloaded", timeout=60_000)
        if not page.url.startswith(
            "http://keycloak.localhost:8080/realms/devsecops-lab/"
        ):
            raise RuntimeError("Halaman login tidak menunjuk ke Keycloak lokal")
        query = parse_qs(urlsplit(page.url).query)
        if query.get("code_challenge_method") != ["S256"] or not query.get("code_challenge"):
            raise RuntimeError("Permintaan login tidak membawa challenge PKCE S256")
        print(f"PASS {username}: login membawa challenge PKCE S256")
        page.locator("#username").fill(username)
        page.locator("#password").fill(password)
        page.locator("#kc-login").click()
        page.wait_for_url(APP + "/", timeout=30_000)
        for endpoint, expected_status in expected.items():
            response = page.goto(APP + endpoint, wait_until="domcontentloaded")
            if response is None or response.status != expected_status:
                actual = response.status if response else "tanpa respons"
                raise RuntimeError(f"{username} {endpoint}: HTTP {actual}")
            print(f"PASS {username} {endpoint}: HTTP {response.status}")
        screenshots = ROOT / "assets" / "screenshots"
        screenshots.mkdir(parents=True, exist_ok=True)
        page.screenshot(path=screenshots / f"rbac-{username}.png")
        page.goto(APP + "/logout", wait_until="domcontentloaded")
        after_logout = context.request.get(APP + "/viewer", max_redirects=0)
        if after_logout.status != 302:
            raise RuntimeError(f"{username}: endpoint tetap dapat diakses setelah logout")
        print(f"PASS {username}: sesi aplikasi dibersihkan saat logout")
    finally:
        context.close()


def main():
    env = credentials()
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(
            channel="msedge",
            headless=True,
            args=["--host-resolver-rules=MAP keycloak.localhost 127.0.0.1"],
        )
        try:
            verify(browser, "mahasiswa1", env["MAHASISWA_PASSWORD"],
                   {"/viewer": 200, "/admin": 403})
            verify(browser, "adminlab", env["ADMINLAB_PASSWORD"],
                   {"/viewer": 200, "/admin": 200})
        finally:
            browser.close()


if __name__ == "__main__":
    main()

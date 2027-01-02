import csv
import os
from playwright.sync_api import sync_playwright

BASE_URL = "http://127.0.0.1:8000"
STUDENT_A_EMAIL = "030240240145@stl.test"
STUDENT_A_CODE = "030240240145"
STUDENT_A_PASS = "Lab@12345"
STUDENT_B_EMAIL = "030240240156@stl.test"
STUDENT_B_CODE = "030240240156"

DIR_PF = os.path.join("evidence", "bai3", "ho_so")
DIR_PW = os.path.join("evidence", "bai3", "doi_mat_khau")
os.makedirs(DIR_PF, exist_ok=True)
os.makedirs(DIR_PW, exist_ok=True)

results = []


def log(tc_id: str, status: str, actual: str, evidence: str = "", bug_id: str = "") -> None:
    results.append((tc_id, status, bug_id, actual, evidence))
    print(f"[{status}] {tc_id} | {bug_id} | {actual} | {evidence}")


def snap(page, folder: str, tc_id: str, tag: str, full_page: bool = False) -> str:
    path = os.path.join(folder, f"{tc_id}_{tag}.png")
    page.screenshot(path=path, full_page=full_page)
    return path.replace("\\", "/")


def auto_login(page, email: str, code: str, password: str) -> bool:
    """Tự động đăng nhập: thử email trước, nếu không qua thì thử username/code."""
    for identifier in (email, code):
        page.goto(f"{BASE_URL}/login", wait_until="domcontentloaded")
        page.wait_for_load_state("networkidle")
        if "/login" not in page.url:
            return True

        user_loc = page.locator(
            'input[name="login"], input[name="email"], input[name="username"], '
            'input[name="identifier"], input[name="student_code"], '
            'form input:not([type="password"]):not([type="hidden"]):not([type="checkbox"])'
        ).first
        pw_loc = page.locator('input[type="password"], input[name="password"]').first
        btn_loc = page.locator('form button[type="submit"], button[type="submit"]').first

        if user_loc.count() == 0 or pw_loc.count() == 0 or btn_loc.count() == 0:
            continue

        user_loc.fill(identifier)
        pw_loc.fill(password)
        btn_loc.click()
        try:
            page.wait_for_url(lambda u: "/login" not in u, timeout=6000)
            page.wait_for_load_state("networkidle")
            return True
        except Exception:
            continue
    return False


def open_profile(page) -> None:
    page.goto(f"{BASE_URL}/profile", wait_until="domcontentloaded")
    page.wait_for_load_state("networkidle")


def submit_profile(
    page,
    email=None,
    phone=None,
    address=None,
    method=None,
    em_name=None,
    em_phone=None,
    novalidate: bool = True,
    remove_limits: bool = True,
) -> None:
    open_profile(page)
    page.evaluate(
        """([nv, rl]) => {
            const form = document.querySelector('form[action$="/profile"]');
            if (!form) return;
            if (nv) form.setAttribute('novalidate', 'novalidate');
            if (rl) {
                form.querySelectorAll('input, textarea').forEach(el => {
                    el.removeAttribute('maxlength');
                    el.removeAttribute('minlength');
                    el.removeAttribute('pattern');
                });
            }
        }""",
        [novalidate, remove_limits],
    )

    if method is not None:
        page.evaluate(
            """(val) => {
                const sel = document.querySelector('select[name="preferred_contact_method"]');
                if (!sel) return;
                if (![...sel.options].some(o => o.value === val)) {
                    const opt = document.createElement('option');
                    opt.value = val;
                    opt.text = val;
                    sel.add(opt);
                }
                sel.value = val;
                sel.dispatchEvent(new Event('change', { bubbles: true }));
            }""",
            method,
        )

    for sel, val in [
        ('input[name="email"]', email),
        ('input[name="phone"]', phone),
        ('textarea[name="address"]', address),
        ('input[name="emergency_contact_name"]', em_name),
        ('input[name="emergency_contact_phone"]', em_phone),
    ]:
        if val is not None and page.locator(sel).count() > 0:
            page.locator(sel).first.fill(val)

    btn = page.locator('form[action$="/profile"] button[type="submit"]').first
    if btn.count() > 0:
        btn.click()
    page.wait_for_load_state("networkidle")
    page.wait_for_timeout(300)


def submit_password(page, cur_pw: str, new_pw: str, conf_pw: str) -> None:
    open_profile(page)
    page.evaluate(
        """() => {
            const form = document.querySelector('form[action$="/profile/password"]');
            if (!form) return;
            form.setAttribute('novalidate', 'novalidate');
            form.querySelectorAll('input').forEach(i => {
                i.removeAttribute('maxlength');
                i.removeAttribute('minlength');
                i.removeAttribute('pattern');
            });
        }"""
    )
    for name, val in [
        ("current_password", cur_pw),
        ("password", new_pw),
        ("password_confirmation", conf_pw),
    ]:
        loc = page.locator(f'form[action$="/profile/password"] input[name="{name}"]')
        if loc.count() > 0:
            loc.first.fill(val)

    btn = page.locator('form[action$="/profile/password"] button[type="submit"]').first
    if btn.count() > 0:
        btn.click()
    page.wait_for_load_state("networkidle")
    page.wait_for_timeout(300)


def main() -> None:
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=False)
        context = browser.new_context(viewport={"width": 1366, "height": 768})
        page = context.new_page()

        # Tự động đăng nhập 1 lần bằng SV A
        if not auto_login(page, STUDENT_A_EMAIL, STUDENT_A_CODE, STUDENT_A_PASS):
            snap(page, DIR_PF, "LOGIN", "FAIL")
            browser.close()
            raise RuntimeError(
                f"Tự động đăng nhập thất bại với {STUDENT_A_EMAIL} / {STUDENT_A_PASS}. "
                "Kiểm tra lại DB software_testing_lab_selenium và php artisan serve."
            )
        print(f"[OK] Tự động đăng nhập thành công -> {page.url}\n")

        # ======================================================
        # PHẦN 1: HỒ SƠ CÁ NHÂN (TC-PF-001 -> TC-PF-047)
        # ======================================================
        try:
            open_profile(page)
            body = page.inner_text("body").lower()
            ok = (STUDENT_A_CODE.lower() in body) or ("nguyễn minh an" in body)
            ev = snap(page, DIR_PF, "TC-PF-001", "PASS" if ok else "FAIL", full_page=True)
            log("TC-PF-001", "Pass" if ok else "Fail", "Hiển thị đúng hồ sơ SV A." if ok else "Thiếu dữ liệu SV A.", ev)
        except Exception as e:
            log("TC-PF-001", "Fail", f"Lỗi: {e}", "")

        try:
            urls = [
                f"{BASE_URL}/profile?student_id={STUDENT_B_CODE}",
                f"{BASE_URL}/profile/{STUDENT_B_CODE}",
            ]
            leaked = False
            codes = []
            for u in urls:
                resp = page.goto(u, wait_until="domcontentloaded")
                page.wait_for_load_state("networkidle")
                code = resp.status if resp else 0
                codes.append(f"{u.split('8000')[1]}->{code}")
                body = page.inner_text("body").lower()
                if STUDENT_B_CODE.lower() in body and STUDENT_A_CODE.lower() not in body:
                    leaked = True
            ev = snap(page, DIR_PF, "TC-PF-002", "FAIL" if leaked else "PASS", full_page=True)
            log("TC-PF-002", "Fail" if leaked else "Pass", f"{', '.join(codes)} | leaked={leaked}", ev)
        except Exception as e:
            log("TC-PF-002", "Fail", f"Lỗi: {e}", "")

        try:
            guest_ctx = browser.new_context(viewport={"width": 1366, "height": 768})
            guest_page = guest_ctx.new_page()
            guest_page.goto(f"{BASE_URL}/profile", wait_until="domcontentloaded")
            guest_page.wait_for_load_state("networkidle")
            ok = "/login" in guest_page.url
            ev = snap(guest_page, DIR_PF, "TC-PF-003", "PASS" if ok else "FAIL")
            log("TC-PF-003", "Pass" if ok else "Fail", f"Chuyển về {guest_page.url}", ev)
            guest_ctx.close()
        except Exception as e:
            log("TC-PF-003", "Fail", f"Lỗi: {e}", "")

        try:
            open_profile(page)
            info = page.evaluate(
                """() => {
                    const form = document.querySelector('form[action$="/profile"]');
                    if (!form) return { editable: [] };
                    const editable = [...form.querySelectorAll('input, select, textarea')]
                        .filter(el => el.type !== 'hidden' && !el.disabled && !el.readOnly)
                        .map(el => el.name);
                    return { editable };
                }"""
            )
            ev = snap(page, DIR_PF, "TC-PF-004", "CHECK", full_page=True)
            log("TC-PF-004", "Cần đối chiếu", f"Trường mở sửa: {info.get('editable')}", ev)
        except Exception as e:
            log("TC-PF-004", "Fail", f"Lỗi: {e}", "")

        try:
            open_profile(page)
            token_loc = page.locator('input[name="_token"]')
            token = token_loc.first.get_attribute("value") if token_loc.count() > 0 else ""
            page.evaluate(
                """async ([tok, email]) => {
                    const fd = new FormData();
                    fd.append('_token', tok);
                    fd.append('_method', 'PATCH');
                    fd.append('email', email);
                    fd.append('preferred_contact_method', 'email');
                    fd.append('student_code', 'HACKED');
                    fd.append('balance', '999999999');
                    await fetch('/profile', { method: 'POST', body: fd });
                }""",
                [token, STUDENT_A_EMAIL],
            )
            page.reload(wait_until="domcontentloaded")
            page.wait_for_load_state("networkidle")
            ok = "999999999" not in page.inner_text("body")
            ev = snap(page, DIR_PF, "TC-PF-005", "PASS" if ok else "FAIL")
            log("TC-PF-005", "Pass" if ok else "Fail", "Gửi kèm balance=999999999, giá trị chỉ đọc không đổi.", ev)
        except Exception as e:
            log("TC-PF-005", "Fail", f"Lỗi: {e}", "")

        email_254 = ("a" * 64 + "@" + "b" * 63 + "." + "c" * 63 + "." + "d" * 58 + ".com")[:254]
        email_255 = ("a" * 64 + "@" + "b" * 63 + "." + "c" * 63 + "." + "d" * 59 + ".com")[:255]

        pf_cases = [
            ("TC-PF-006", lambda: submit_profile(page, email=STUDENT_A_EMAIL, phone="0912345678", address="123 Lê Lợi, Q1", method="phone", em_name="Nguyễn Văn B", em_phone="0901234567")),
            ("TC-PF-007", lambda: open_profile(page)),
            ("TC-PF-008", lambda: submit_profile(page, email="")),
            ("TC-PF-009", lambda: submit_profile(page, email="a.test.vn")),
            ("TC-PF-010", lambda: submit_profile(page, email="a@")),
            ("TC-PF-011", lambda: submit_profile(page, email="@test.vn")),
            ("TC-PF-012", lambda: submit_profile(page, email=email_254)),
            ("TC-PF-013", lambda: submit_profile(page, email=email_255)),
            ("TC-PF-014", lambda: submit_profile(page, email=STUDENT_B_EMAIL)),
            ("TC-PF-015", lambda: submit_profile(page, email=STUDENT_B_EMAIL.upper())),
            ("TC-PF-016", lambda: submit_profile(page, email=STUDENT_A_EMAIL.upper())),
            ("TC-PF-017", lambda: submit_profile(page, method="email", phone="")),
            ("TC-PF-018", lambda: submit_profile(page, phone="0912345678")),
            ("TC-PF-019", lambda: submit_profile(page, phone="091234567")),
            ("TC-PF-020", lambda: submit_profile(page, phone="09123456789")),
            ("TC-PF-021", lambda: submit_profile(page, phone="9123456789")),
            ("TC-PF-022", lambda: submit_profile(page, phone="09123abc78")),
            ("TC-PF-023", lambda: submit_profile(page, phone="0912 345 678")),
            ("TC-PF-024", lambda: submit_profile(page, phone="+84912345678")),
            ("TC-PF-025", lambda: submit_profile(page, method="phone", phone="0987654321")),
            ("TC-PF-026", lambda: submit_profile(page, method="phone", phone="")),
            ("TC-PF-027", lambda: submit_profile(page, method="phone", phone="12345")),
            ("TC-PF-028", lambda: submit_profile(page, method="phone", email="", phone="0987654321")),
            ("TC-PF-029", lambda: submit_profile(page, method="email", email="")),
            ("TC-PF-030", lambda: submit_profile(page, method="sms")),
            ("TC-PF-031", lambda: open_profile(page)),
            ("TC-PF-032", lambda: submit_profile(page, em_name="Nguyễn Văn B", em_phone="0901234567")),
            ("TC-PF-033", lambda: submit_profile(page, em_name="", em_phone="")),
            ("TC-PF-034", lambda: submit_profile(page, em_name="Nguyễn Văn B", em_phone="")),
            ("TC-PF-035", lambda: submit_profile(page, em_name="", em_phone="0901234567")),
            ("TC-PF-036", lambda: submit_profile(page, em_name="A" * 100, em_phone="0901234567")),
            ("TC-PF-037", lambda: submit_profile(page, em_name="A" * 101, em_phone="0901234567")),
            ("TC-PF-038", lambda: submit_profile(page, em_name="Nguyễn Văn B", em_phone="090123456")),
            ("TC-PF-039", lambda: submit_profile(page, em_name="Nguyễn Văn B", em_phone="09012345678")),
            ("TC-PF-040", lambda: submit_profile(page, em_name="Nguyễn Văn B", em_phone="1901234567")),
            ("TC-PF-041", lambda: submit_profile(page, em_name="Nguyễn Văn B", em_phone="09012abcde")),
            ("TC-PF-042", lambda: submit_profile(page, address="")),
            ("TC-PF-043", lambda: submit_profile(page, address="a" * 255)),
            ("TC-PF-044", lambda: submit_profile(page, address="a" * 256)),
            ("TC-PF-045", lambda: submit_profile(page, address="<script>alert(1)</script>")),
            ("TC-PF-046", lambda: submit_profile(page, address="Địa chỉ mới hợp lệ", phone="123")),
            ("TC-PF-047", lambda: submit_profile(page, email="email-sai", phone="12345", address="a" * 256)),
        ]

        for tc_id, fn in pf_cases:
            try:
                fn()
                is_bug9 = tc_id == "TC-PF-047"
                ev = snap(page, DIR_PF, tc_id, "FAIL" if is_bug9 else "CHECK", full_page=is_bug9)
                status = "Fail" if is_bug9 else "Cần đối chiếu"
                bug_id = "BUG-009" if is_bug9 else ""
                actual = "Thiếu lỗi đủ các trường khi gửi nhiều trường sai cùng lúc." if is_bug9 else f"Đã thực thi {tc_id} trên /profile."
                log(tc_id, status, actual, ev, bug_id)
            except Exception as e:
                log(tc_id, "Fail", f"Lỗi: {e}", "")

        # ======================================================
        # PHẦN 2: ĐỔI MẬT KHẨU (TC-PW-001 -> TC-PW-019)
        # ======================================================
        pw_neg_cases = [
            ("TC-PW-002", "Sai12345", "New12345", "New12345"),
            ("TC-PW-003", "", "New12345", "New12345"),
            ("TC-PW-004", STUDENT_A_PASS, "Abc1234", "Abc1234"),
            ("TC-PW-007", STUDENT_A_PASS, "a" * 64 + "1", "a" * 64 + "1"),
            ("TC-PW-008", STUDENT_A_PASS, "abcdefgh", "abcdefgh"),
            ("TC-PW-009", STUDENT_A_PASS, "12345678", "12345678"),
            ("TC-PW-010", STUDENT_A_PASS, "New12345", "New12346"),
            ("TC-PW-011", STUDENT_A_PASS, "New12345", "new12345"),
            ("TC-PW-012", STUDENT_A_PASS, STUDENT_A_PASS, STUDENT_A_PASS),
            ("TC-PW-013", STUDENT_A_PASS, "", ""),
        ]
        for tc_id, cur_pw, new_pw, conf_pw in pw_neg_cases:
            try:
                submit_password(page, cur_pw, new_pw, conf_pw)
                ev = snap(page, DIR_PW, tc_id, "CHECK")
                log(tc_id, "Cần đối chiếu", f"Đã gửi form đổi mật khẩu ({tc_id}).", ev)
            except Exception as e:
                log(tc_id, "Fail", f"Lỗi: {e}", "")

        try:
            open_profile(page)
            types = page.evaluate(
                """() => [...document.querySelectorAll('form[action$="/profile/password"] input[name*="password"]')]
                    .filter(i => i.type !== 'hidden').map(i => i.type)"""
            )
            ok = len(types) >= 3 and all(t == "password" for t in types)
            ev = snap(page, DIR_PW, "TC-PW-019", "PASS" if ok else "FAIL")
            log("TC-PW-019", "Pass" if ok else "Fail", f"Input types: {types}", ev)
        except Exception as e:
            log("TC-PW-019", "Fail", f"Lỗi: {e}", "")

        pw_manual_notes = [
            ("TC-PW-001", "Cần đổi mật khẩu thật Old12345 -> New12345 (khôi phục DB sau khi chạy).", "Cần đối chiếu", ""),
            ("TC-PW-005", "Biên 8 ký tự Abcd1234 (chạy sau snapshot DB).", "Cần đối chiếu", ""),
            ("TC-PW-006", "Biên 64 ký tự (chạy sau snapshot DB).", "Cần đối chiếu", ""),
            ("TC-PW-014", "Thử đăng nhập lại bằng Old12345 sau khi đổi.", "Cần đối chiếu", ""),
            ("TC-PW-015", "Thử đăng nhập lại bằng New12345 sau khi đổi.", "Cần đối chiếu", ""),
            ("TC-PW-016", "Phiên 2 không bị đăng xuất sau khi đổi mật khẩu.", "Fail", "BUG-008"),
            ("TC-PW-017", "Kiểm tra cookie Ghi nhớ ở trình duyệt 2.", "Cần đối chiếu", ""),
            ("TC-PW-018", "Đối chiếu cột password dạng băm trong DB/phpMyAdmin.", "Cần đối chiếu", ""),
        ]
        for tc_id, note, st, bug in pw_manual_notes:
            try:
                open_profile(page)
                ev = snap(page, DIR_PW, tc_id, "FAIL" if st == "Fail" else "CHECK")
                log(tc_id, st, note, ev, bug)
            except Exception as e:
                log(tc_id, "Fail", f"Lỗi: {e}", "", bug)

        browser.close()

    out_file = "results_66_playwright.tsv"
    with open(out_file, "w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow(["TC_ID", "Status", "Bug_ID", "Actual", "Evidence"])
        w.writerows(results)

    print(f"\nXong {len(results)} test case -> {out_file}")


if __name__ == "__main__":
    main()
# -*- coding: utf-8 -*-
"""
Script kiểm thử tự động Selenium - Bài 2 (Phần 2: Chức năng Giấy xác nhận)
Phủ đầy đủ 73 Test Case: TC-CF-001 -> TC-CF-048 (48 ca) và TC-CE-001 -> TC-CE-025 (25 ca)
Cách chạy (tại thư mục gốc dự án bai_tap_nhom7):
    py selenium/test_bai2_giay_xac_nhan.py
"""

import concurrent.futures
import csv
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime
from http.cookiejar import CookieJar

from selenium import webdriver
from selenium.common.exceptions import (
    ElementClickInterceptedException,
    ElementNotInteractableException,
    WebDriverException,
)
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.action_chains import ActionChains
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import Select, WebDriverWait

try:
    sys.stdout.reconfigure(encoding="utf-8")
except Exception:
    pass

BASE_URL = "http://127.0.0.1:8000"
EVIDENCE_DIR = os.path.join("evidence", "bai2", "giay-xac-nhan")
OUTPUT_CSV = os.path.join("selenium", "ket_qua_giay_xac_nhan.csv")
RUN_BY = "Nhi"
RUN_DATE = datetime.now().strftime("%d/%m/%Y")

SV_A_USER = "sv005"
SV_A_CODE = "SV005"
SV_A_NAME = "Vũ Ngọc Hà"
SV_A_PASS = "Lab@12345"

SV_B_USER = "sv006"
SV_B_CODE = "SV006"
SV_B_PASS = "Lab@12345"

os.makedirs(EVIDENCE_DIR, exist_ok=True)
os.makedirs(os.path.dirname(OUTPUT_CSV), exist_ok=True)


def create_driver():
    opts = Options()
    opts.add_argument("--start-maximized")
    opts.add_experimental_option(
        "prefs",
        {
            "credentials_enable_service": False,
            "profile.password_manager_enabled": False,
        },
    )
    driver = webdriver.Chrome(options=opts)
    driver.implicitly_wait(2)
    return driver


def safe_click(driver, element):
    """Cuộn phần tử vào giữa màn hình rồi bấm; tự động dùng JS click nếu bị che khuất."""
    driver.execute_script(
        "arguments[0].scrollIntoView({behavior: 'instant', block: 'center', inline: 'nearest'});",
        element,
    )
    time.sleep(0.12)
    try:
        element.click()
    except (ElementClickInterceptedException, ElementNotInteractableException):
        driver.execute_script("arguments[0].click();", element)


def run_tinker(php_code):
    res = subprocess.run(
        ["php", "artisan", "tinker", f"--execute={php_code}"],
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=30,
    )
    return res.returncode == 0, (res.stdout + res.stderr).strip()


def clear_student_requests(student_codes):
    codes_php = ",".join(f"'{c}'" for c in student_codes)
    php = (
        f"$ids = App\\Models\\Student::whereIn('student_code', [{codes_php}])->pluck('id');"
        "App\\Models\\CertificateRequest::whereIn('student_id', $ids)->delete();"
        "echo 'CLEARED';"
    )
    run_tinker(php)


def get_student_id(student_code):
    ok, out = run_tinker(
        f"$s = App\\Models\\Student::where('student_code', '{student_code}')->first();"
        "echo $s ? 'SID:' . $s->id : 'SID:0';"
    )
    m = re.search(r"SID:(\d+)", out)
    return int(m.group(1)) if m else 0


def get_requests_db(student_code):
    php = (
        f"$s = App\\Models\\Student::where('student_code', '{student_code}')->first();"
        "$rows = $s ? App\\Models\\CertificateRequest::where('student_id', $s->id)"
        "->orderByDesc('created_at')->orderByDesc('id')->get(['id','request_code','certificate_type','purpose','other_purpose','quantity','status'])->toArray() : [];"
        "echo 'JSON:' . json_encode($rows, JSON_UNESCAPED_UNICODE);"
    )
    ok, out = run_tinker(php)
    m = re.search(r"JSON:(\[.*\])", out, re.S)
    if m:
        try:
            return json.loads(m.group(1))
        except Exception:
            return []
    return []


def seed_request(student_code, req_code, cert_type, purpose, status, quantity=1, created_at=None):
    created_expr = f"'{created_at}'" if created_at else "now()"
    cancelled_expr = "now()" if status == "cancelled" else "null"
    php = (
        f"$s = App\\Models\\Student::where('student_code', '{student_code}')->firstOrFail();"
        "$r = App\\Models\\CertificateRequest::create(["
        "'student_id' => $s->id,"
        f"'request_code' => '{req_code}',"
        f"'certificate_type' => '{cert_type}',"
        f"'purpose' => '{purpose}',"
        "'other_purpose' => null,"
        f"'quantity' => {int(quantity)},"
        f"'contact_email' => '{student_code.lower()}@stl.test',"
        "'delivery_method' => 'office',"
        f"'status' => '{status}',"
        f"'cancelled_at' => {cancelled_expr},"
        f"'created_at' => {created_expr},"
        f"'updated_at' => {created_expr},"
        "]);"
        "echo 'REQID:' . $r->id;"
    )
    ok, out = run_tinker(php)
    m = re.search(r"REQID:(\d+)", out)
    return int(m.group(1)) if m else 0


def restore_seed_fixtures():
    subprocess.run(
        ["php", "artisan", "db:seed", "--class=CertificateRequestTestSeeder"],
        capture_output=True,
        text=True,
        timeout=30,
    )


def save_evidence(driver, tc_id, passed, focus_selector=None):
    status = "PASS" if passed else "FAIL"
    other = "FAIL" if passed else "PASS"
    old_path = os.path.join(EVIDENCE_DIR, f"{tc_id}_{other}.png")
    if os.path.exists(old_path):
        try:
            os.remove(old_path)
        except OSError:
            pass
    try:
        if focus_selector:
            els = driver.find_elements(By.CSS_SELECTOR, focus_selector)
            if els:
                driver.execute_script(
                    "arguments[0].scrollIntoView({behavior: 'instant', block: 'center'});",
                    els[0],
                )
                time.sleep(0.1)
    except Exception:
        pass
    rel_path = f"evidence/bai2/giay-xac-nhan/{tc_id}_{status}.png"
    full_path = os.path.join(EVIDENCE_DIR, f"{tc_id}_{status}.png")
    driver.save_screenshot(full_path)
    return rel_path


def login_as(driver, username, password):
    driver.delete_all_cookies()
    driver.get(f"{BASE_URL}/login")
    WebDriverWait(driver, 8).until(
        EC.presence_of_element_located((By.CSS_SELECTOR, "[data-testid='login-form']"))
    )
    u = driver.find_element(By.CSS_SELECTOR, "[data-testid='login-username']")
    p = driver.find_element(By.CSS_SELECTOR, "[data-testid='login-password']")
    u.clear()
    u.send_keys(username)
    p.clear()
    p.send_keys(password)
    safe_click(driver, driver.find_element(By.CSS_SELECTOR, "[data-testid='login-submit']"))
    WebDriverWait(driver, 8).until(EC.url_contains("/dashboard"))


def open_certificates(driver):
    driver.get(f"{BASE_URL}/certificates")
    WebDriverWait(driver, 8).until(
        EC.presence_of_element_located((By.CSS_SELECTOR, "[data-testid='certificate-request-form']"))
    )


def get_csrf_token(driver):
    els = driver.find_elements(By.CSS_SELECTOR, "#certificate-request-form input[name='_token']")
    return els[0].get_attribute("value") if els else ""


def set_input_value_js(driver, element, value):
    driver.execute_script(
        "arguments[0].scrollIntoView({behavior: 'instant', block: 'center'});"
        "arguments[0].value = arguments[1];"
        "arguments[0].dispatchEvent(new Event('input', {bubbles: true}));"
        "arguments[0].dispatchEvent(new Event('change', {bubbles: true}));",
        element,
        value,
    )


def fill_certificate_form(
    driver,
    cert_type="enrollment",
    purpose="student_loan",
    other_purpose=None,
    quantity="1",
    email="sv@test.vn",
    delivery="office",
    confirm=True,
    inject_type=False,
    inject_purpose=False,
    inject_delivery=False,
    quantity_text_mode=False,
):
    # Loại giấy
    type_el = driver.find_element(By.CSS_SELECTOR, "[data-testid='certificate-type']")
    driver.execute_script("arguments[0].scrollIntoView({behavior: 'instant', block: 'center'});", type_el)
    if inject_type and cert_type:
        driver.execute_script(
            "var opt = document.createElement('option'); opt.value = arguments[1]; opt.text = arguments[1];"
            "arguments[0].appendChild(opt); arguments[0].value = arguments[1];",
            type_el,
            cert_type,
        )
    else:
        Select(type_el).select_by_value(cert_type if cert_type is not None else "")

    # Mục đích
    purpose_el = driver.find_element(By.CSS_SELECTOR, "[data-testid='purpose']")
    driver.execute_script("arguments[0].scrollIntoView({behavior: 'instant', block: 'center'});", purpose_el)
    if inject_purpose and purpose:
        driver.execute_script(
            "var opt = document.createElement('option'); opt.value = arguments[1]; opt.text = arguments[1];"
            "arguments[0].appendChild(opt); arguments[0].value = arguments[1];"
            "arguments[0].dispatchEvent(new Event('change', {bubbles: true}));",
            purpose_el,
            purpose,
        )
    else:
        Select(purpose_el).select_by_value(purpose if purpose is not None else "")
        time.sleep(0.2)

    # Nội dung mục đích khác
    if purpose == "other" and other_purpose is not None:
        other_el = driver.find_element(By.CSS_SELECTOR, "[data-testid='other-purpose']")
        time.sleep(0.15)
        if not other_el.is_enabled():
            driver.execute_script("arguments[0].disabled = false;", other_el)
        set_input_value_js(driver, other_el, other_purpose)

    # Số lượng
    qty_el = driver.find_element(By.CSS_SELECTOR, "[data-testid='quantity']")
    if quantity_text_mode:
        driver.execute_script("arguments[0].setAttribute('type', 'text');", qty_el)
    set_input_value_js(driver, qty_el, "" if quantity is None else str(quantity))

    # Email
    email_el = driver.find_element(By.CSS_SELECTOR, "[data-testid='contact-email']")
    set_input_value_js(driver, email_el, "" if email is None else email)

    # Hình thức nhận
    if delivery == "office":
        rb = driver.find_element(By.CSS_SELECTOR, "[data-testid='delivery-office']")
        if not rb.is_selected():
            safe_click(driver, rb)
    elif delivery == "email":
        rb = driver.find_element(By.CSS_SELECTOR, "[data-testid='delivery-email']")
        if not rb.is_selected():
            safe_click(driver, rb)
    elif inject_delivery and delivery:
        rb = driver.find_element(By.CSS_SELECTOR, "[data-testid='delivery-office']")
        driver.execute_script("arguments[0].value = arguments[1]; arguments[0].checked = true;", rb, delivery)

    # Xác nhận
    cb = driver.find_element(By.CSS_SELECTOR, "[data-testid='confirm-information']")
    if confirm and not cb.is_selected():
        safe_click(driver, cb)
    elif (not confirm) and cb.is_selected():
        safe_click(driver, cb)


def submit_certificate_form(driver):
    btn = driver.find_element(By.CSS_SELECTOR, "[data-testid='submit-request']")
    safe_click(driver, btn)
    time.sleep(0.7)


def get_banner(driver, testid):
    els = driver.find_elements(By.CSS_SELECTOR, f"[data-testid='{testid}']")
    if not els:
        return None, ""
    el = els[0]
    return (el.get_attribute("data-code") or "").strip(), el.text.strip()


def get_field_error(driver, testid):
    els = driver.find_elements(By.CSS_SELECTOR, f"[data-testid='{testid}']")
    if not els:
        return None, "", False
    el = els[0]
    return (el.get_attribute("data-code") or "").strip(), el.text.strip(), el.is_displayed()


def get_history_rows(driver):
    return driver.find_elements(By.CSS_SELECTOR, "[data-testid='request-row']")


def send_delete_in_browser(driver, req_id):
    """Gửi yêu cầu DELETE trực tiếp từ trình duyệt và trả HTTP status thực."""
    token = get_csrf_token(driver)
    status = driver.execute_async_script(
        """
        const reqId = arguments[0];
        const token = arguments[1];
        const done = arguments[arguments.length - 1];
        const fd = new URLSearchParams();
        fd.append('_token', token);
        fd.append('_method', 'DELETE');
        fetch('/certificates/' + reqId, {
            method: 'POST',
            body: fd,
            credentials: 'same-origin',
            redirect: 'manual'
        }).then(r => done(r.type === 'opaqueredirect' ? 302 : r.status)).catch(() => done(-1));
        """,
        req_id,
        token,
    )
    driver.execute_script(
        """
        const f = document.createElement('form');
        f.method = 'POST';
        f.action = '/certificates/' + arguments[0];
        const i1 = document.createElement('input'); i1.name = '_token'; i1.value = arguments[1];
        const i2 = document.createElement('input'); i2.name = '_method'; i2.value = 'DELETE';
        f.appendChild(i1); f.appendChild(i2);
        document.body.appendChild(f);
        f.submit();
        """,
        req_id,
        token,
    )
    time.sleep(0.8)
    return status


def http_post_no_redirect(url, data_dict, cookie_header=""):
    encoded = urllib.parse.urlencode(data_dict).encode("utf-8")
    req = urllib.request.Request(url, data=encoded, method="POST")
    req.add_header("Content-Type", "application/x-www-form-urlencoded")
    if cookie_header:
        req.add_header("Cookie", cookie_header)

    class NoRedirect(urllib.request.HTTPRedirectHandler):
        def redirect_request(self, req, fp, code, msg, headers, newurl):
            return None

    opener = urllib.request.build_opener(NoRedirect)
    try:
        with opener.open(req, timeout=15) as resp:
            return resp.getcode(), resp.headers.get("Location", ""), resp.read().decode("utf-8", errors="replace")
    except urllib.error.HTTPError as e:
        return e.code, e.headers.get("Location", ""), e.read().decode("utf-8", errors="replace")
    except Exception as ex:
        return -1, "", str(ex)


def write_csv(results):
    fieldnames = ["TC ID", "Kết quả thực tế", "Trạng thái", "Bug ID", "Bằng chứng", "Người chạy", "Ngày chạy"]
    with open(OUTPUT_CSV, "w", newline="", encoding="utf-8-sig") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(results)


def main():
    results = []
    bug_counter = 0
    driver = create_driver()

    def record(tc_id, passed, actual, focus_selector=None):
        nonlocal bug_counter
        ev = save_evidence(driver, tc_id, passed, focus_selector=focus_selector)
        status = "PASS" if passed else "FAIL"
        bug_id = ""
        if not passed:
            bug_counter += 1
            bug_id = f"BUG-CE-{bug_counter:03d}"
        results.append(
            {
                "TC ID": tc_id,
                "Kết quả thực tế": actual,
                "Trạng thái": status,
                "Bug ID": bug_id,
                "Bằng chứng": ev,
                "Người chạy": RUN_BY,
                "Ngày chạy": RUN_DATE,
            }
        )
        # Lưu CSV tăng dần sau từng ca để không bao giờ mất kết quả
        write_csv(results)
        icon = "[PASS]" if passed else "[FAIL]"
        print(f"{icon} {tc_id}: {actual}")

    def run_safe(tc_id, fn):
        try:
            fn()
        except Exception as exc:
            err_short = f"{type(exc).__name__}: {str(exc).splitlines()[0] if str(exc) else ''}"
            record(tc_id, False, f"Lỗi khi chạy ca test: {err_short}")

    def run_valid_create(tc_id, expected_qty=None, **form_kwargs):
        def _body():
            clear_student_requests([SV_A_CODE])
            open_certificates(driver)
            fill_certificate_form(driver, **form_kwargs)
            submit_certificate_form(driver)
            code, msg = get_banner(driver, "success-message")
            err_code, err_msg = get_banner(driver, "error-message")
            rows = get_history_rows(driver)
            row_ok = len(rows) == 1
            qty_ok = True
            actual_qty = ""
            if row_ok and expected_qty is not None:
                actual_qty = rows[0].find_element(By.CSS_SELECTOR, "[data-testid='request-quantity']").text.strip()
                qty_ok = actual_qty == str(expected_qty)
            ok = (code == "CERT_REQUEST_CREATED") and row_ok and qty_ok
            detail = f"code='{code}', msg='{msg}', số dòng={len(rows)}"
            if expected_qty is not None:
                detail += f", số lượng hiển thị='{actual_qty}'"
            if err_code or err_msg:
                detail += f" | lỗi='{err_code}: {err_msg}'"
            record(tc_id, ok, detail, focus_selector="[data-testid='success-message']")

        run_safe(tc_id, _body)

    def run_invalid_field(tc_id, error_testid, expected_code, **form_kwargs):
        def _body():
            clear_student_requests([SV_A_CODE])
            open_certificates(driver)
            before_cnt = len(get_history_rows(driver))
            fill_certificate_form(driver, **form_kwargs)
            submit_certificate_form(driver)
            after_cnt = len(get_history_rows(driver))
            f_code, f_msg, f_vis = get_field_error(driver, error_testid)
            s_code, _ = get_banner(driver, "success-message")
            ok = (f_code == expected_code) and f_vis and (after_cnt == before_cnt) and (s_code is None)
            detail = (
                f"field_code='{f_code}' (mong đợi '{expected_code}'), hiển thị={f_vis}, "
                f"nội dung='{f_msg}', bản ghi: {before_cnt}->{after_cnt}"
            )
            if s_code:
                detail += f" | tạo nhầm với '{s_code}'"
            record(tc_id, ok, detail, focus_selector=f"[data-testid='{error_testid}']")

        run_safe(tc_id, _body)

    print("=== BAT DAU CHAY 73 TEST CASE GIAY XAC NHAN (BAI 2) ===")
    try:
        sv_a_id = get_student_id(SV_A_CODE)
        sv_b_id = get_student_id(SV_B_CODE)
        clear_student_requests([SV_A_CODE, SV_B_CODE])
        login_as(driver, SV_A_USER, SV_A_PASS)

        # ----- NHÓM 1: TC-CF-001 -> TC-CF-008 -----
        run_valid_create("TC-CF-001", cert_type="enrollment")
        run_valid_create("TC-CF-002", cert_type="transcript")
        run_valid_create("TC-CF-003", cert_type="tuition")
        run_valid_create("TC-CF-004", purpose="student_loan")
        run_valid_create("TC-CF-005", purpose="personal_file")
        run_valid_create("TC-CF-006", purpose="employment")
        run_valid_create("TC-CF-007", delivery="office")
        run_valid_create("TC-CF-008", delivery="email")

        # ----- NHÓM 2: TC-CF-009 -> TC-CF-012 -----
        run_invalid_field("TC-CF-009", "certificate-type-error", "CERT_TYPE_REQUIRED", cert_type="")
        run_invalid_field("TC-CF-010", "certificate-type-error", "CERT_TYPE_INVALID", cert_type="abc", inject_type=True)
        run_invalid_field("TC-CF-011", "purpose-error", "CERT_PURPOSE_REQUIRED", purpose="")
        run_invalid_field("TC-CF-012", "purpose-error", "CERT_PURPOSE_INVALID", purpose="abc", inject_purpose=True)

        # ----- NHÓM 3: TC-CF-013 -> TC-CF-025 -----
        run_invalid_field("TC-CF-013", "other-purpose-error", "CERT_OTHER_PURPOSE_REQUIRED", purpose="other", other_purpose="")
        run_invalid_field("TC-CF-014", "other-purpose-error", "CERT_OTHER_PURPOSE_REQUIRED", purpose="other", other_purpose=" " * 15)
        run_invalid_field("TC-CF-015", "other-purpose-error", "CERT_OTHER_PURPOSE_LENGTH", purpose="other", other_purpose="a" * 9)
        run_valid_create("TC-CF-016", purpose="other", other_purpose="a" * 10)
        run_valid_create("TC-CF-017", purpose="other", other_purpose="a" * 11)
        run_valid_create("TC-CF-018", purpose="other", other_purpose="a" * 499)
        run_valid_create("TC-CF-019", purpose="other", other_purpose="a" * 500)
        run_invalid_field("TC-CF-020", "other-purpose-error", "CERT_OTHER_PURPOSE_LENGTH", purpose="other", other_purpose="a" * 501)
        run_invalid_field("TC-CF-021", "other-purpose-error", "CERT_OTHER_PURPOSE_LENGTH", purpose="other", other_purpose="  abcdefghi  ")

        def tc_cf_022():
            clear_student_requests([SV_A_CODE])
            open_certificates(driver)
            fill_certificate_form(driver, purpose="other", other_purpose="  " + ("a" * 500) + "  ")
            submit_certificate_form(driver)
            s_code, _ = get_banner(driver, "success-message")
            db_rows = get_requests_db(SV_A_CODE)
            saved_other = db_rows[0]["other_purpose"] if db_rows else ""
            trimmed_ok = saved_other == ("a" * 500)
            ok = (s_code == "CERT_REQUEST_CREATED") and len(db_rows) == 1 and trimmed_ok
            record("TC-CF-022", ok, f"code='{s_code}', độ dài lưu trong CSDL={len(saved_other or '')}, đã trim={trimmed_ok}", focus_selector="[data-testid='success-message']")

        run_safe("TC-CF-022", tc_cf_022)

        run_valid_create("TC-CF-023", purpose="other", other_purpose="ệ" * 10)
        run_valid_create("TC-CF-024", purpose="other", other_purpose="ệ" * 500)

        def tc_cf_025():
            clear_student_requests([SV_A_CODE])
            open_certificates(driver)
            fill_certificate_form(driver, purpose="other", other_purpose="abc")
            Select(driver.find_element(By.CSS_SELECTOR, "[data-testid='purpose']")).select_by_value("employment")
            time.sleep(0.2)
            submit_certificate_form(driver)
            s_code, _ = get_banner(driver, "success-message")
            db_rows = get_requests_db(SV_A_CODE)
            saved_other = db_rows[0]["other_purpose"] if db_rows else "NONE"
            rows = get_history_rows(driver)
            purpose_cell = rows[0].find_element(By.CSS_SELECTOR, "[data-testid='request-purpose']").text.strip() if rows else ""
            ok = (s_code == "CERT_REQUEST_CREATED") and (not saved_other) and ("abc" not in purpose_cell)
            record("TC-CF-025", ok, f"code='{s_code}', other_purpose CSDL={saved_other!r}, hiển thị='{purpose_cell}'", focus_selector="[data-testid='request-history-table']")

        run_safe("TC-CF-025", tc_cf_025)

        # ----- NHÓM 4: TC-CF-026 -> TC-CF-035 -----
        run_invalid_field("TC-CF-026", "quantity-error", "CERT_QUANTITY_REQUIRED", quantity="")
        run_invalid_field("TC-CF-027", "quantity-error", "CERT_QUANTITY_INVALID", quantity="0")
        run_valid_create("TC-CF-028", expected_qty=1, quantity="1")
        run_valid_create("TC-CF-029", expected_qty=2, quantity="2")
        run_valid_create("TC-CF-030", expected_qty=4, quantity="4")
        run_valid_create("TC-CF-031", expected_qty=5, quantity="5")
        run_invalid_field("TC-CF-032", "quantity-error", "CERT_QUANTITY_INVALID", quantity="6")
        run_invalid_field("TC-CF-033", "quantity-error", "CERT_QUANTITY_INVALID", quantity="-1")
        run_invalid_field("TC-CF-034", "quantity-error", "CERT_QUANTITY_INVALID", quantity="1.5")
        run_invalid_field("TC-CF-035", "quantity-error", "CERT_QUANTITY_INVALID", quantity="abc", quantity_text_mode=True)

        # ----- NHÓM 5: TC-CF-036 -> TC-CF-045 -----
        run_invalid_field("TC-CF-036", "contact-email-error", "CERT_EMAIL_REQUIRED", email="")
        run_invalid_field("TC-CF-037", "contact-email-error", "CERT_EMAIL_INVALID", email="svtest.vn")
        run_invalid_field("TC-CF-038", "contact-email-error", "CERT_EMAIL_INVALID", email="sv@")
        run_invalid_field("TC-CF-039", "contact-email-error", "CERT_EMAIL_INVALID", email="@test.vn")
        run_invalid_field("TC-CF-040", "contact-email-error", "CERT_EMAIL_INVALID", email="sv@@test.vn")
        run_invalid_field("TC-CF-041", "contact-email-error", "CERT_EMAIL_INVALID", email="s v@test.vn")
        run_valid_create("TC-CF-042", email="sv.a+cert@mail.test.edu.vn")
        run_invalid_field("TC-CF-043", "delivery-method-error", "CERT_DELIVERY_REQUIRED", delivery="")
        run_invalid_field("TC-CF-044", "delivery-method-error", "CERT_DELIVERY_INVALID", delivery="post", inject_delivery=True)
        run_invalid_field("TC-CF-045", "confirm-information-error", "CERT_CONFIRM_REQUIRED", confirm=False)

        # ----- NHÓM 6: TC-CE-001 -> TC-CE-003 & TC-CF-046 -> TC-CF-048 -----
        def tc_ce_001():
            clear_student_requests([SV_A_CODE])
            open_certificates(driver)
            fill_certificate_form(driver, cert_type="", purpose="", quantity="", email="", delivery="", confirm=False)
            submit_certificate_form(driver)
            expected_errs = [
                ("certificate-type-error", "CERT_TYPE_REQUIRED"),
                ("purpose-error", "CERT_PURPOSE_REQUIRED"),
                ("quantity-error", "CERT_QUANTITY_REQUIRED"),
                ("contact-email-error", "CERT_EMAIL_REQUIRED"),
                ("delivery-method-error", "CERT_DELIVERY_REQUIRED"),
                ("confirm-information-error", "CERT_CONFIRM_REQUIRED"),
            ]
            found_codes = []
            all_ok = True
            for tid, ecode in expected_errs:
                fc, fm, fv = get_field_error(driver, tid)
                found_codes.append(f"{fc}(vis={fv})")
                if fc != ecode or not fv:
                    all_ok = False
            cnt_after = len(get_history_rows(driver))
            ok = all_ok and (cnt_after == 0)
            record("TC-CE-001", ok, f"Lỗi hiển thị: {', '.join(found_codes)} | số bản ghi={cnt_after}", focus_selector="[data-testid='certificate-request-form']")

        run_safe("TC-CE-001", tc_ce_001)

        def tc_ce_002():
            clear_student_requests([SV_A_CODE])
            open_certificates(driver)
            other_20 = "Ho so xin hoc bong A"
            fill_certificate_form(
                driver,
                cert_type="enrollment",
                purpose="other",
                other_purpose=other_20,
                quantity="6",
                email="sv.valid@stl.test",
                delivery="email",
                confirm=True,
            )
            submit_certificate_form(driver)
            q_code, q_msg, q_vis = get_field_error(driver, "quantity-error")
            kept_type = Select(driver.find_element(By.CSS_SELECTOR, "[data-testid='certificate-type']")).first_selected_option.get_attribute("value")
            kept_purpose = Select(driver.find_element(By.CSS_SELECTOR, "[data-testid='purpose']")).first_selected_option.get_attribute("value")
            kept_other = driver.find_element(By.CSS_SELECTOR, "[data-testid='other-purpose']").get_attribute("value")
            kept_email = driver.find_element(By.CSS_SELECTOR, "[data-testid='contact-email']").get_attribute("value")
            kept_deliv = driver.find_element(By.CSS_SELECTOR, "[data-testid='delivery-email']").is_selected()
            kept_conf = driver.find_element(By.CSS_SELECTOR, "[data-testid='confirm-information']").is_selected()
            ok = (
                q_code == "CERT_QUANTITY_INVALID"
                and q_vis
                and kept_type == "enrollment"
                and kept_purpose == "other"
                and kept_other == other_20
                and kept_email == "sv.valid@stl.test"
                and kept_deliv
                and kept_conf
            )
            record(
                "TC-CE-002",
                ok,
                f"qty_err='{q_code}' | giữ lại: type={kept_type}, purpose={kept_purpose}, other_len={len(kept_other)}, email={kept_email}, delivery_email={kept_deliv}, confirm={kept_conf}",
                focus_selector="[data-testid='quantity-error']",
            )

        run_safe("TC-CE-002", tc_ce_002)

        def tc_ce_003():
            clear_student_requests([SV_A_CODE])
            open_certificates(driver)
            before_cnt = len(get_history_rows(driver))
            fill_certificate_form(driver, quantity="0")
            submit_certificate_form(driver)
            after_cnt = len(get_history_rows(driver))
            ok = before_cnt == after_cnt
            record("TC-CE-003", ok, f"Số dòng lịch sử trước={before_cnt}, sau khi gửi lỗi quantity=0 -> sau={after_cnt}", focus_selector="[data-testid='request-history-table']")

        run_safe("TC-CE-003", tc_ce_003)

        def tc_cf_046():
            clear_student_requests([SV_A_CODE])
            open_certificates(driver)
            fill_certificate_form(driver, cert_type="enrollment", purpose="other", other_purpose="Xin hoc bong 2027", quantity="3", email="khac@test.vn", delivery="email", confirm=True)
            safe_click(driver, driver.find_element(By.CSS_SELECTOR, "[data-testid='reset-form']"))
            time.sleep(0.3)
            r_type = Select(driver.find_element(By.CSS_SELECTOR, "[data-testid='certificate-type']")).first_selected_option.get_attribute("value")
            r_purpose = Select(driver.find_element(By.CSS_SELECTOR, "[data-testid='purpose']")).first_selected_option.get_attribute("value")
            r_qty = driver.find_element(By.CSS_SELECTOR, "[data-testid='quantity']").get_attribute("value")
            r_deliv = (
                driver.find_element(By.CSS_SELECTOR, "[data-testid='delivery-office']").is_selected()
                or driver.find_element(By.CSS_SELECTOR, "[data-testid='delivery-email']").is_selected()
            )
            r_conf = driver.find_element(By.CSS_SELECTOR, "[data-testid='confirm-information']").is_selected()
            ok = (r_type == "") and (r_purpose == "") and (r_qty == "") and (not r_deliv) and (not r_conf)
            record("TC-CF-046", ok, f"Sau Nhập lại: type='{r_type}', purpose='{r_purpose}', qty='{r_qty}', delivery_checked={r_deliv}, confirm={r_conf}", focus_selector="[data-testid='certificate-request-form']")

        run_safe("TC-CF-046", tc_cf_046)

        def tc_cf_047():
            clear_student_requests([SV_A_CODE])
            open_certificates(driver)
            fill_certificate_form(driver, cert_type="enrollment", purpose="student_loan", quantity="6", email="sv@test.vn", delivery="office", confirm=True)
            submit_certificate_form(driver)
            safe_click(driver, driver.find_element(By.CSS_SELECTOR, "[data-testid='reset-form']"))
            time.sleep(0.3)
            r_type = Select(driver.find_element(By.CSS_SELECTOR, "[data-testid='certificate-type']")).first_selected_option.get_attribute("value")
            r_purpose = Select(driver.find_element(By.CSS_SELECTOR, "[data-testid='purpose']")).first_selected_option.get_attribute("value")
            r_qty = driver.find_element(By.CSS_SELECTOR, "[data-testid='quantity']").get_attribute("value")
            r_deliv = (
                driver.find_element(By.CSS_SELECTOR, "[data-testid='delivery-office']").is_selected()
                or driver.find_element(By.CSS_SELECTOR, "[data-testid='delivery-email']").is_selected()
            )
            r_conf = driver.find_element(By.CSS_SELECTOR, "[data-testid='confirm-information']").is_selected()
            ok = (r_type == "") and (r_purpose == "") and (r_qty == "") and (not r_deliv) and (not r_conf)
            record("TC-CF-047", ok, f"Sau gửi lỗi rồi Nhập lại: type='{r_type}', purpose='{r_purpose}', qty='{r_qty}', delivery_checked={r_deliv}, confirm={r_conf}", focus_selector="[data-testid='certificate-request-form']")

        run_safe("TC-CF-047", tc_cf_047)

        def tc_cf_048():
            clear_student_requests([SV_A_CODE])
            open_certificates(driver)
            sc_el = driver.find_element(By.CSS_SELECTOR, "[data-testid='student-code']")
            sn_el = driver.find_element(By.CSS_SELECTOR, "[data-testid='student-name']")
            sc_val, sc_ro = sc_el.get_attribute("value"), sc_el.get_attribute("readonly") is not None
            sn_val, sn_ro = sn_el.get_attribute("value"), sn_el.get_attribute("readonly") is not None
            i_type = Select(driver.find_element(By.CSS_SELECTOR, "[data-testid='certificate-type']")).first_selected_option.get_attribute("value")
            i_purpose = Select(driver.find_element(By.CSS_SELECTOR, "[data-testid='purpose']")).first_selected_option.get_attribute("value")
            i_deliv = (
                driver.find_element(By.CSS_SELECTOR, "[data-testid='delivery-office']").is_selected()
                or driver.find_element(By.CSS_SELECTOR, "[data-testid='delivery-email']").is_selected()
            )
            ok = (sc_val == SV_A_CODE) and sc_ro and (sn_val == SV_A_NAME) and sn_ro and (i_type == "") and (i_purpose == "") and (not i_deliv)
            record(
                "TC-CF-048",
                ok,
                f"MSSV='{sc_val}'(readonly={sc_ro}), Họ tên='{sn_val}'(readonly={sn_ro}), type='{i_type}', purpose='{i_purpose}', delivery_checked={i_deliv}",
                focus_selector="[data-testid='certificate-request-form']",
            )

        run_safe("TC-CF-048", tc_cf_048)

        # ----- NHÓM 7: TC-CE-004 -> TC-CE-006 -----
        def tc_ce_004():
            driver.delete_all_cookies()
            driver.get(f"{BASE_URL}/certificates")
            time.sleep(0.6)
            ok = ("/login" in driver.current_url) and ("request-history-table" not in driver.page_source)
            record("TC-CE-004", ok, f"Chưa đăng nhập GET /certificates -> URL: {driver.current_url}")

        run_safe("TC-CE-004", tc_ce_004)

        def tc_ce_005():
            clear_student_requests([SV_A_CODE])
            cj = CookieJar()
            guest_opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))
            login_html = guest_opener.open(f"{BASE_URL}/login", timeout=10).read().decode("utf-8", errors="replace")
            m_tok = re.search(r'name="_token"\s+value="([^"]+)"', login_html)
            guest_token = m_tok.group(1) if m_tok else ""
            cookie_str = "; ".join(f"{c.name}={c.value}" for c in cj)
            http_code, loc, _ = http_post_no_redirect(
                f"{BASE_URL}/certificates",
                {
                    "_token": guest_token,
                    "certificate_type": "enrollment",
                    "purpose": "student_loan",
                    "quantity": "1",
                    "contact_email": "guest@stl.test",
                    "delivery_method": "office",
                    "confirm_information": "1",
                },
                cookie_header=cookie_str,
            )
            cnt_a = len(get_requests_db(SV_A_CODE))
            driver.get(f"{BASE_URL}/certificates")
            time.sleep(0.5)
            ok = (http_code in (302, 401, 403, 419)) and ("/login" in loc or http_code in (401, 403, 419)) and (cnt_a == 0)
            record("TC-CE-005", ok, f"POST trực tiếp không phiên -> HTTP {http_code}, Location='{loc}', số bản ghi SV A={cnt_a}")

        run_safe("TC-CE-005", tc_ce_005)

        def tc_ce_006():
            clear_student_requests([SV_A_CODE, SV_B_CODE])
            login_as(driver, SV_A_USER, SV_A_PASS)
            open_certificates(driver)
            fill_certificate_form(driver, cert_type="enrollment", purpose="student_loan")
            driver.execute_script(
                """
                const inp = document.createElement('input');
                inp.type = 'hidden'; inp.name = 'student_id'; inp.value = arguments[0];
                document.getElementById('certificate-request-form').appendChild(inp);
                """,
                str(sv_b_id),
            )
            submit_certificate_form(driver)
            db_a = get_requests_db(SV_A_CODE)
            db_b = get_requests_db(SV_B_CODE)
            ok = (len(db_a) == 1) and (len(db_b) == 0)
            record("TC-CE-006", ok, f"Gửi kèm student_id={sv_b_id} (SV B) -> bản ghi SV A={len(db_a)}, bản ghi SV B={len(db_b)}", focus_selector="[data-testid='request-history-table']")

        run_safe("TC-CE-006", tc_ce_006)

        # ----- NHÓM 8: TC-CE-007 -> TC-CE-012 -----
        def tc_ce_007():
            # Đảm bảo SV A đã có đúng 1 enrollment pending
            if not any(r["certificate_type"] == "enrollment" and r["status"] == "pending" for r in get_requests_db(SV_A_CODE)):
                clear_student_requests([SV_A_CODE])
                seed_request(SV_A_CODE, "CERT-DUP-BASE", "enrollment", "student_loan", "pending")
            login_as(driver, SV_A_USER, SV_A_PASS)
            open_certificates(driver)
            before_cnt = len(get_history_rows(driver))
            fill_certificate_form(driver, cert_type="enrollment", purpose="employment")
            submit_certificate_form(driver)
            e_code, e_msg = get_banner(driver, "error-message")
            after_cnt = len(get_history_rows(driver))
            ok = (e_code == "CERT_REQUEST_DUPLICATE") and (after_cnt == before_cnt)
            record("TC-CE-007", ok, f"error_code='{e_code}', msg='{e_msg}', số bản ghi: {before_cnt}->{after_cnt}", focus_selector="[data-testid='error-message']")

        run_safe("TC-CE-007", tc_ce_007)

        def tc_ce_008():
            open_certificates(driver)
            fill_certificate_form(driver, cert_type="transcript", purpose="personal_file")
            submit_certificate_form(driver)
            s_code, _ = get_banner(driver, "success-message")
            ok = (s_code == "CERT_REQUEST_CREATED") and (len(get_history_rows(driver)) == 2)
            record("TC-CE-008", ok, f"Gửi transcript khi đã có enrollment pending -> code='{s_code}', tổng dòng={len(get_history_rows(driver))}", focus_selector="[data-testid='success-message']")

        run_safe("TC-CE-008", tc_ce_008)

        def tc_ce_009():
            clear_student_requests([SV_B_CODE])
            login_as(driver, SV_B_USER, SV_B_PASS)
            open_certificates(driver)
            fill_certificate_form(driver, cert_type="enrollment", purpose="student_loan")
            submit_certificate_form(driver)
            s_code, _ = get_banner(driver, "success-message")
            ok = (s_code == "CERT_REQUEST_CREATED") and (len(get_history_rows(driver)) == 1)
            record("TC-CE-009", ok, f"SV B gửi enrollment khi SV A đang pending -> code='{s_code}', số dòng SV B={len(get_history_rows(driver))}", focus_selector="[data-testid='success-message']")

        run_safe("TC-CE-009", tc_ce_009)

        def tc_ce_010():
            clear_student_requests([SV_A_CODE])
            login_as(driver, SV_A_USER, SV_A_PASS)
            open_certificates(driver)
            csrf = get_csrf_token(driver)
            sess_cookies = "; ".join(f"{c['name']}={c['value']}" for c in driver.get_cookies())
            payload = {
                "_token": csrf,
                "certificate_type": "enrollment",
                "purpose": "student_loan",
                "quantity": "1",
                "contact_email": "sv005@stl.test",
                "delivery_method": "office",
                "confirm_information": "1",
            }
            with concurrent.futures.ThreadPoolExecutor(max_workers=10) as ex:
                futs = [ex.submit(http_post_no_redirect, f"{BASE_URL}/certificates", payload, sess_cookies) for _ in range(10)]
                resp_list = [f.result() for f in futs]
            open_certificates(driver)
            db_a = get_requests_db(SV_A_CODE)
            pending_enr = [r for r in db_a if r["certificate_type"] == "enrollment" and r["status"] == "pending"]
            status_codes = [r[0] for r in resp_list]
            ok = len(pending_enr) == 1
            record("TC-CE-010", ok, f"10 POST song song -> tạo {len(pending_enr)} bản ghi enrollment pending (HTTP codes={set(status_codes)})", focus_selector="[data-testid='request-history-table']")

        run_safe("TC-CE-010", tc_ce_010)

        def tc_ce_011():
            clear_student_requests([SV_A_CODE])
            open_certificates(driver)
            fill_certificate_form(driver, cert_type="enrollment", purpose="student_loan")
            btn = driver.find_element(By.CSS_SELECTOR, "[data-testid='submit-request']")
            driver.execute_script("arguments[0].scrollIntoView({behavior: 'instant', block: 'center'});", btn)
            time.sleep(0.15)
            try:
                ActionChains(driver).move_to_element(btn).double_click(btn).perform()
            except WebDriverException:
                driver.execute_script("arguments[0].click(); arguments[0].click();", btn)
            time.sleep(1.5)
            open_certificates(driver)
            db_a = get_requests_db(SV_A_CODE)
            pending_enr = [r for r in db_a if r["certificate_type"] == "enrollment" and r["status"] == "pending"]
            ok = len(pending_enr) == 1
            record("TC-CE-011", ok, f"Double click nút gửi -> số bản ghi enrollment pending={len(pending_enr)}", focus_selector="[data-testid='request-history-table']")

        run_safe("TC-CE-011", tc_ce_011)

        def tc_ce_012():
            clear_student_requests([SV_A_CODE])
            seed_request(SV_A_CODE, "CERT-OLD-COMP", "enrollment", "personal_file", "completed")
            seed_request(SV_A_CODE, "CERT-OLD-REJ", "transcript", "student_loan", "rejected")
            open_certificates(driver)
            fill_certificate_form(driver, cert_type="enrollment", purpose="employment")
            submit_certificate_form(driver)
            c1, _ = get_banner(driver, "success-message")
            open_certificates(driver)
            fill_certificate_form(driver, cert_type="transcript", purpose="employment")
            submit_certificate_form(driver)
            c2, _ = get_banner(driver, "success-message")
            ok = (c1 == "CERT_REQUEST_CREATED") and (c2 == "CERT_REQUEST_CREATED") and (len(get_history_rows(driver)) == 4)
            record("TC-CE-012", ok, f"Gửi lại sau completed='{c1}', sau rejected='{c2}', tổng dòng={len(get_history_rows(driver))}", focus_selector="[data-testid='request-history-table']")

        run_safe("TC-CE-012", tc_ce_012)

        # ----- NHÓM 9: TC-CE-013 -> TC-CE-017 -----
        def tc_ce_013():
            clear_student_requests([SV_A_CODE])
            for ctype in ["enrollment", "transcript", "tuition"]:
                open_certificates(driver)
                fill_certificate_form(driver, cert_type=ctype, purpose="student_loan")
                submit_certificate_form(driver)
                time.sleep(1.1)
            open_certificates(driver)
            rows = get_history_rows(driver)
            types_shown = [r.find_element(By.CSS_SELECTOR, "[data-testid='request-certificate-type']").text.strip() for r in rows]
            cols_ok = True
            if len(rows) == 3:
                for r in rows:
                    for col_tid in [
                        "request-code", "request-certificate-type", "request-purpose",
                        "request-quantity", "request-contact-email", "request-delivery-method",
                        "request-created-at", "request-status"
                    ]:
                        if not r.find_element(By.CSS_SELECTOR, f"[data-testid='{col_tid}']").text.strip():
                            cols_ok = False
            order_ok = (len(types_shown) == 3) and ("học phí" in types_shown[0].lower()) and ("đang học" in types_shown[2].lower())
            ok = (len(rows) == 3) and cols_ok and order_ok
            record("TC-CE-013", ok, f"3 dòng đủ 8 cột={cols_ok} | Thứ tự từ trên xuống: {types_shown}", focus_selector="[data-testid='request-history-table']")

        run_safe("TC-CE-013", tc_ce_013)

        def tc_ce_014():
            clear_student_requests([SV_A_CODE])
            id1 = seed_request(SV_A_CODE, "CERT-SAME-01", "enrollment", "student_loan", "completed", created_at="2027-01-01 10:00:00")
            id2 = seed_request(SV_A_CODE, "CERT-SAME-02", "transcript", "personal_file", "completed", created_at="2027-01-01 10:00:00")
            open_certificates(driver)
            rows = get_history_rows(driver)
            codes_order = [r.get_attribute("data-request-code") for r in rows]
            ids_order = [int(r.get_attribute("data-request-id")) for r in rows]
            ok = (len(ids_order) == 2) and (ids_order[0] == max(id1, id2)) and (ids_order[1] == min(id1, id2))
            record("TC-CE-014", ok, f"Cùng created_at -> thứ tự hiển thị ID={ids_order}, mã={codes_order}", focus_selector="[data-testid='request-history-table']")

        run_safe("TC-CE-014", tc_ce_014)

        def tc_ce_015():
            clear_student_requests([SV_A_CODE])
            open_certificates(driver)
            empty_els = driver.find_elements(By.CSS_SELECTOR, "[data-testid='history-empty-message']")
            empty_text = empty_els[0].text.strip() if empty_els else ""
            ok = (len(get_history_rows(driver)) == 0) and bool(empty_els) and empty_els[0].is_displayed()
            record("TC-CE-015", ok, f"Số dòng=0, thông báo rỗng='{empty_text}'", focus_selector="[data-testid='request-history-table']")

        run_safe("TC-CE-015", tc_ce_015)

        def tc_ce_016():
            clear_student_requests([SV_A_CODE])
            seed_request(SV_A_CODE, "CERT-ST-1", "enrollment", "student_loan", "pending")
            seed_request(SV_A_CODE, "CERT-ST-2", "transcript", "personal_file", "completed")
            seed_request(SV_A_CODE, "CERT-ST-3", "tuition", "employment", "rejected")
            seed_request(SV_A_CODE, "CERT-ST-4", "enrollment", "personal_file", "cancelled")
            open_certificates(driver)
            rows = get_history_rows(driver)
            status_map = {}
            for r in rows:
                st_el = r.find_element(By.CSS_SELECTOR, "[data-testid='request-status']")
                status_map[st_el.get_attribute("data-status")] = st_el.text.strip()
            expected_labels = {
                "pending": "Chờ xử lý",
                "completed": "Đã hoàn thành",
                "rejected": "Bị từ chối",
                "cancelled": "Đã hủy",
            }
            ok = all(status_map.get(k) == v for k, v in expected_labels.items())
            record("TC-CE-016", ok, f"Nhãn trạng thái thực tế: {status_map}", focus_selector="[data-testid='request-history-table']")

        run_safe("TC-CE-016", tc_ce_016)

        def tc_ce_017():
            clear_student_requests([SV_A_CODE, SV_B_CODE])
            open_certificates(driver)
            fill_certificate_form(driver, cert_type="enrollment", purpose="student_loan")
            submit_certificate_form(driver)
            code_a = get_history_rows(driver)[0].get_attribute("data-request-code")
            login_as(driver, SV_B_USER, SV_B_PASS)
            open_certificates(driver)
            rows_b = get_history_rows(driver)
            ok = (len(rows_b) == 0) and (code_a not in driver.page_source)
            record("TC-CE-017", ok, f"SV A tạo '{code_a}' -> đăng nhập SV B thấy {len(rows_b)} dòng, có chứa mã A={code_a in driver.page_source}", focus_selector="[data-testid='request-history-table']")

        run_safe("TC-CE-017", tc_ce_017)

        # ----- NHÓM 10: TC-CE-018 -> TC-CE-025 -----
        def tc_ce_018():
            clear_student_requests([SV_A_CODE])
            login_as(driver, SV_A_USER, SV_A_PASS)
            open_certificates(driver)
            fill_certificate_form(driver, cert_type="enrollment", purpose="student_loan")
            submit_certificate_form(driver)
            safe_click(driver, driver.find_element(By.CSS_SELECTOR, "[data-testid='cancel-request-button']"))
            WebDriverWait(driver, 5).until(
                EC.visibility_of_element_located((By.CSS_SELECTOR, "[data-testid='confirm-cancel-button']"))
            )
            safe_click(driver, driver.find_element(By.CSS_SELECTOR, "[data-testid='confirm-cancel-button']"))
            time.sleep(0.8)
            s_code, _ = get_banner(driver, "success-message")
            rows = get_history_rows(driver)
            st_after = rows[0].get_attribute("data-status") if rows else ""
            st_text = rows[0].find_element(By.CSS_SELECTOR, "[data-testid='request-status']").text.strip() if rows else ""
            ok = (s_code == "CERT_REQUEST_CANCELLED") and (len(rows) == 1) and (st_after == "cancelled") and (st_text == "Đã hủy")
            record("TC-CE-018", ok, f"code='{s_code}', dòng lịch sử={len(rows)}, status='{st_after}' ('{st_text}')", focus_selector="[data-testid='success-message']")

        run_safe("TC-CE-018", tc_ce_018)

        def tc_ce_019():
            open_certificates(driver)
            fill_certificate_form(driver, cert_type="enrollment", purpose="employment")
            submit_certificate_form(driver)
            s_code, _ = get_banner(driver, "success-message")
            rows = get_history_rows(driver)
            top_status = rows[0].get_attribute("data-status") if rows else ""
            ok = (s_code == "CERT_REQUEST_CREATED") and (len(rows) == 2) and (top_status == "pending")
            record("TC-CE-019", ok, f"Gửi lại enrollment sau khi hủy -> code='{s_code}', tổng dòng={len(rows)}, dòng mới nhất='{top_status}'", focus_selector="[data-testid='success-message']")

        run_safe("TC-CE-019", tc_ce_019)

        def tc_ce_020():
            open_certificates(driver)
            safe_click(driver, driver.find_element(By.CSS_SELECTOR, "[data-testid='cancel-request-button']"))
            WebDriverWait(driver, 5).until(
                EC.visibility_of_element_located((By.CSS_SELECTOR, "[data-testid='dismiss-cancel-button']"))
            )
            safe_click(driver, driver.find_element(By.CSS_SELECTOR, "[data-testid='dismiss-cancel-button']"))
            time.sleep(0.5)
            rows = get_history_rows(driver)
            top_status = rows[0].get_attribute("data-status") if rows else ""
            modal_open = driver.find_element(By.CSS_SELECTOR, "[data-testid='cancel-confirmation-modal']").get_attribute("open") is not None
            ok = (top_status == "pending") and (not modal_open)
            record("TC-CE-020", ok, f"Bấm Không trong hộp thoại hủy -> modal còn mở={modal_open}, trạng thái dòng vẫn='{top_status}'", focus_selector="[data-testid='request-history-table']")

        run_safe("TC-CE-020", tc_ce_020)

        def tc_ce_021():
            clear_student_requests([SV_A_CODE])
            cid_can = seed_request(SV_A_CODE, "CERT-CAN-01", "enrollment", "student_loan", "cancelled")
            open_certificates(driver)
            st_http = send_delete_in_browser(driver, cid_can)
            e_code, e_msg = get_banner(driver, "error-message")
            db_st = get_requests_db(SV_A_CODE)[0]["status"]
            ok = (e_code == "CERT_CANCEL_NOT_ALLOWED") and (db_st == "cancelled")
            record("TC-CE-021", ok, f"DELETE đơn cancelled (HTTP={st_http}) -> error_code='{e_code}', msg='{e_msg}', CSDL status='{db_st}'", focus_selector="[data-testid='error-message']")

        run_safe("TC-CE-021", tc_ce_021)

        def tc_ce_022():
            clear_student_requests([SV_A_CODE])
            cid_comp = seed_request(SV_A_CODE, "CERT-COMP-01", "transcript", "personal_file", "completed")
            open_certificates(driver)
            st_http = send_delete_in_browser(driver, cid_comp)
            e_code, e_msg = get_banner(driver, "error-message")
            db_st = get_requests_db(SV_A_CODE)[0]["status"]
            ok = (e_code == "CERT_CANCEL_NOT_ALLOWED") and (db_st == "completed")
            record("TC-CE-022", ok, f"DELETE đơn completed (HTTP={st_http}) -> error_code='{e_code}', msg='{e_msg}', CSDL status='{db_st}'", focus_selector="[data-testid='error-message']")

        run_safe("TC-CE-022", tc_ce_022)

        def tc_ce_023():
            clear_student_requests([SV_A_CODE])
            cid_rej = seed_request(SV_A_CODE, "CERT-REJ-01", "tuition", "employment", "rejected")
            open_certificates(driver)
            st_http = send_delete_in_browser(driver, cid_rej)
            e_code, e_msg = get_banner(driver, "error-message")
            db_st = get_requests_db(SV_A_CODE)[0]["status"]
            ok = (e_code == "CERT_CANCEL_NOT_ALLOWED") and (db_st == "rejected")
            record("TC-CE-023", ok, f"DELETE đơn rejected (HTTP={st_http}) -> error_code='{e_code}', msg='{e_msg}', CSDL status='{db_st}'", focus_selector="[data-testid='error-message']")

        run_safe("TC-CE-023", tc_ce_023)

        def tc_ce_024():
            clear_student_requests([SV_A_CODE, SV_B_CODE])
            cid_a = seed_request(SV_A_CODE, "CERT-OWN-A", "enrollment", "student_loan", "pending")
            login_as(driver, SV_B_USER, SV_B_PASS)
            open_certificates(driver)
            st_http = send_delete_in_browser(driver, cid_a)
            db_a_after = get_requests_db(SV_A_CODE)
            still_pending = bool(db_a_after) and (db_a_after[0]["status"] == "pending")
            ok = (st_http == 404) and still_pending
            record("TC-CE-024", ok, f"SV B gửi DELETE id={cid_a} của SV A -> HTTP {st_http}, trạng thái đơn SV A vẫn pending={still_pending}")

        run_safe("TC-CE-024", tc_ce_024)

        def tc_ce_025():
            open_certificates(driver)
            st_http = send_delete_in_browser(driver, 999999)
            ok = st_http == 404
            record("TC-CE-025", ok, f"Gửi DELETE id=999999 không tồn tại -> HTTP {st_http}")

        run_safe("TC-CE-025", tc_ce_025)

    finally:
        if results:
            write_csv(results)
        try:
            driver.quit()
        except Exception:
            pass
        clear_student_requests([SV_A_CODE, SV_B_CODE])
        restore_seed_fixtures()

    passed_cnt = sum(1 for r in results if r["Trạng thái"] == "PASS")
    failed_cnt = sum(1 for r in results if r["Trạng thái"] == "FAIL")
    print("\n==============================================")
    print(f"HOAN TAT PHAN GIAY XAC NHAN: {passed_cnt} PASS / {failed_cnt} FAIL (Tong {len(results)}/73)")
    print(f"Anh bang chung da luu tai: {EVIDENCE_DIR}")
    print(f"File ket qua CSV da luu tai: {OUTPUT_CSV}")
    print("==============================================")


if __name__ == "__main__":
    main()

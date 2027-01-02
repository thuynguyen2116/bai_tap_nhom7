# -*- coding: utf-8 -*-
"""
Script kiểm thử tự động Selenium - Bài 2 (Phần 1: Chức năng Đăng nhập)
Phủ đầy đủ 29 Test Case: TC-LG-001 -> TC-LG-029
Cách chạy (tại thư mục gốc dự án bai_tap_nhom7):
    py selenium/test_bai2_dang_nhap.py
"""

import csv
import os
import subprocess
import sys
import time
from datetime import datetime

from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

# Bảo đảm in tiếng Việt không bị lỗi font trên Git Bash / PowerShell Windows
try:
    sys.stdout.reconfigure(encoding="utf-8")
except Exception:
    pass

BASE_URL = "http://127.0.0.1:8000"
EVIDENCE_DIR = os.path.join("evidence", "bai2", "dang-nhap")
OUTPUT_CSV = os.path.join("selenium", "ket_qua_dang_nhap.csv")
RUN_BY = "Nhi"
RUN_DATE = datetime.now().strftime("%d/%m/%Y")

VALID_USER = "sv001"
VALID_EMAIL = "sv001@stl.test"
VALID_PASS = "Lab@12345"

os.makedirs(EVIDENCE_DIR, exist_ok=True)
os.makedirs(os.path.dirname(OUTPUT_CSV), exist_ok=True)


def create_driver():
    opts = Options()
    opts.add_argument("--window-size=1280,900")
    # Tắt thông báo lưu mật khẩu của Chrome để ảnh chụp màn hình sạch
    opts.add_experimental_option(
        "prefs",
        {
            "credentials_enable_service": False,
            "profile.password_manager_enabled": False,
        },
    )
    driver = webdriver.Chrome(options=opts)
    driver.implicitly_wait(3)
    return driver


def save_evidence(driver, tc_id, passed):
    status = "PASS" if passed else "FAIL"
    other_status = "FAIL" if passed else "PASS"
    old_path = os.path.join(EVIDENCE_DIR, f"{tc_id}_{other_status}.png")
    if os.path.exists(old_path):
        try:
            os.remove(old_path)
        except OSError:
            pass
    rel_path = f"evidence/bai2/dang-nhap/{tc_id}_{status}.png"
    full_path = os.path.join(EVIDENCE_DIR, f"{tc_id}_{status}.png")
    driver.save_screenshot(full_path)
    return rel_path


def run_tinker(php_code):
    """Chạy nhanh lệnh Laravel Tinker để chuẩn bị/khôi phục dữ liệu test (TC-LG-014, 015)."""
    res = subprocess.run(
        ["php", "artisan", "tinker", f"--execute={php_code}"],
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=30,
    )
    return res.returncode == 0, (res.stdout + res.stderr).strip()


def set_user_password(username, new_password):
    escaped = new_password.replace("\\", "\\\\").replace("'", "\\'")
    code = (
        f"$u = App\\Models\\User::where('username', '{username}')->first();"
        f"if ($u) {{ $u->password = '{escaped}'; $u->failed_login_count = 0; $u->locked_until = null; $u->save(); echo 'OK'; }}"
    )
    return run_tinker(code)


def unlock_seed_users():
    code = (
        "App\\Models\\User::whereIn('username', ['sv001','sv002','sv003','sv004','sv005','sv006'])"
        "->update(['failed_login_count' => 0, 'locked_until' => null]); echo 'UNLOCKED';"
    )
    return run_tinker(code)


def open_login(driver):
    driver.delete_all_cookies()
    driver.get(f"{BASE_URL}/login")
    WebDriverWait(driver, 8).until(
        EC.presence_of_element_located((By.CSS_SELECTOR, "[data-testid='login-form']"))
    )


def submit_login(driver, username, password, remember=False, use_enter=False):
    u_el = driver.find_element(By.CSS_SELECTOR, "[data-testid='login-username']")
    p_el = driver.find_element(By.CSS_SELECTOR, "[data-testid='login-password']")
    u_el.clear()
    p_el.clear()
    if username:
        u_el.send_keys(username)
    if password:
        p_el.send_keys(password)
    if remember:
        cb = driver.find_element(By.CSS_SELECTOR, "input[name='remember']")
        if not cb.is_selected():
            cb.click()
    if use_enter:
        p_el.send_keys(Keys.ENTER)
    else:
        driver.find_element(By.CSS_SELECTOR, "[data-testid='login-submit']").click()
    time.sleep(0.8)


def get_error_text(driver):
    els = driver.find_elements(By.CSS_SELECTOR, "[data-testid='login-error']")
    return " | ".join(e.text.strip() for e in els if e.text.strip())


def do_logout(driver):
    btns = driver.find_elements(
        By.CSS_SELECTOR, "form[action*='logout'] button, [data-testid='logout-button']"
    )
    if btns:
        btns[0].click()
        time.sleep(0.8)
        return True
    # Fallback nếu nút logout nằm trong menu
    forms = driver.find_elements(By.CSS_SELECTOR, "form[action*='logout']")
    if forms:
        driver.execute_script("arguments[0].submit();", forms[0])
        time.sleep(0.8)
        return True
    return False


def main():
    results = []
    bug_counter = 0
    driver = create_driver()

    def record(tc_id, passed, actual, custom_driver=None):
        nonlocal bug_counter
        d = custom_driver or driver
        ev = save_evidence(d, tc_id, passed)
        status = "PASS" if passed else "FAIL"
        bug_id = ""
        if not passed:
            bug_counter += 1
            bug_id = f"BUG-LG-{bug_counter:03d}"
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
        icon = "[PASS]" if passed else "[FAIL]"
        print(f"{icon} {tc_id}: {actual}")

    print("=== BAT DAU CHAY 29 TEST CASE DANG NHAP (BAI 2) ===")
    try:
        # TC-LG-001: Đăng nhập bằng username hợp lệ
        open_login(driver)
        submit_login(driver, VALID_USER, VALID_PASS)
        ok = "/dashboard" in driver.current_url
        record("TC-LG-001", ok, f"URL hiện tại: {driver.current_url}" + ("" if ok else f" | Lỗi: {get_error_text(driver)}"))

        # TC-LG-002: Đăng nhập bằng email
        open_login(driver)
        submit_login(driver, VALID_EMAIL, VALID_PASS)
        ok = "/dashboard" in driver.current_url
        record("TC-LG-002", ok, f"URL hiện tại: {driver.current_url}" + ("" if ok else f" | Lỗi: {get_error_text(driver)}"))

        # TC-LG-003: Bỏ trống username
        open_login(driver)
        submit_login(driver, "", VALID_PASS)
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Vui lòng nhập thông tin username" in err)
        record("TC-LG-003", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-004: Bỏ trống password
        open_login(driver)
        submit_login(driver, VALID_USER, "")
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Vui lòng nhập thông tin password" in err)
        record("TC-LG-004", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-005: Bỏ trống cả hai
        open_login(driver)
        submit_login(driver, "", "")
        err = get_error_text(driver)
        page_text = driver.find_element(By.TAG_NAME, "body").text
        has_u = "Vui lòng nhập thông tin username" in page_text
        has_p = "Vui lòng nhập thông tin password" in page_text
        ok = ("/login" in driver.current_url) and has_u and has_p
        record(
            "TC-LG-005",
            ok,
            f"URL: {driver.current_url} | Thông báo hiển thị: '{err}' (có lỗi username={has_u}, có lỗi password={has_p})",
        )

        # TC-LG-006: Username 1 ký tự (không tồn tại)
        open_login(driver)
        submit_login(driver, "z", VALID_PASS)
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Thông tin đăng nhập không hợp lệ." in err)
        record("TC-LG-006", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-007: Username 49 ký tự
        open_login(driver)
        submit_login(driver, "a" * 49, VALID_PASS)
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Thông tin đăng nhập không hợp lệ." in err) and ("50 ký tự" not in err)
        record("TC-LG-007", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-008: Username 50 ký tự
        open_login(driver)
        submit_login(driver, "a" * 50, VALID_PASS)
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Thông tin đăng nhập không hợp lệ." in err) and ("50 ký tự" not in err)
        record("TC-LG-008", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-009: Username 51 ký tự
        open_login(driver)
        submit_login(driver, "a" * 51, VALID_PASS)
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Username có nhiều nhất 50 ký tự" in err)
        record("TC-LG-009", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-010: Email dài 51 ký tự (42 ký tự + "@stl.test" = 51 ký tự)
        open_login(driver)
        long_email = ("a" * 42) + "@stl.test"
        submit_login(driver, long_email, VALID_PASS)
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Username có nhiều nhất 50 ký tự" in err)
        record("TC-LG-010", ok, f"Email {len(long_email)} ký tự | URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-011: Password 49 ký tự (sai mật khẩu)
        open_login(driver)
        submit_login(driver, "sv002", "a" * 49)
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Thông tin đăng nhập không hợp lệ." in err) and ("50 ký tự" not in err)
        record("TC-LG-011", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-012: Password 50 ký tự (sai mật khẩu)
        open_login(driver)
        submit_login(driver, "sv003", "a" * 50)
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Thông tin đăng nhập không hợp lệ." in err) and ("50 ký tự" not in err)
        record("TC-LG-012", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-013: Password 51 ký tự
        open_login(driver)
        submit_login(driver, "sv004", "a" * 51)
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Password có nhiều nhất 50 ký tự" in err)
        record("TC-LG-013", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-014 & TC-LG-015: Dùng tài khoản sv006 đổi mật khẩu tạm rồi khôi phục lại ngay
        try:
            pass_50 = "Ab1" + ("a" * 47)  # đúng 50 ký tự
            set_ok, msg = set_user_password("sv006", pass_50)
            open_login(driver)
            submit_login(driver, "sv006", pass_50)
            ok = set_ok and ("/dashboard" in driver.current_url)
            record(
                "TC-LG-014",
                ok,
                f"Đổi mật khẩu sv006 50 ký tự ({'OK' if set_ok else msg}) -> URL: {driver.current_url}"
                + ("" if ok else f" | Lỗi: {get_error_text(driver)}"),
            )

            pass_60 = "Ab1" + ("a" * 57)  # đúng 60 ký tự
            set_ok, msg = set_user_password("sv006", pass_60)
            open_login(driver)
            submit_login(driver, "sv006", pass_60)
            err = get_error_text(driver)
            ok = ("/login" in driver.current_url) and ("Password có nhiều nhất 50 ký tự" in err)
            record(
                "TC-LG-015",
                ok,
                f"Đổi mật khẩu sv006 60 ký tự -> URL: {driver.current_url} | Thông báo: '{err}'",
            )
        finally:
            set_user_password("sv006", VALID_PASS)

        # TC-LG-016: Username đúng, mật khẩu sai
        open_login(driver)
        submit_login(driver, "sv005", "Sai12345")
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Thông tin đăng nhập không hợp lệ." in err)
        record("TC-LG-016", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-017: Username không tồn tại, mật khẩu đúng của A
        open_login(driver)
        submit_login(driver, "khong_ton_tai", VALID_PASS)
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Thông tin đăng nhập không hợp lệ." in err)
        record("TC-LG-017", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-018: Cả hai sai
        open_login(driver)
        submit_login(driver, "khong_ton_tai", "Sai12345")
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Thông tin đăng nhập không hợp lệ." in err)
        record("TC-LG-018", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-019: Email không tồn tại
        open_login(driver)
        submit_login(driver, "none@test.vn", VALID_PASS)
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Thông tin đăng nhập không hợp lệ." in err)
        record("TC-LG-019", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-020: Mật khẩu khác hoa/thường
        open_login(driver)
        submit_login(driver, "sv002", VALID_PASS.swapcase())
        err = get_error_text(driver)
        ok = ("/login" in driver.current_url) and ("Thông tin đăng nhập không hợp lệ." in err)
        record("TC-LG-020", ok, f"URL: {driver.current_url} | Thông báo: '{err}'")

        # TC-LG-021: SQL injection ở username
        open_login(driver)
        submit_login(driver, "' OR '1'='1", "x")
        err = get_error_text(driver)
        is_500 = "500" in driver.title or "Server Error" in driver.page_source
        ok = ("/login" in driver.current_url) and ("Thông tin đăng nhập không hợp lệ." in err) and (not is_500)
        record("TC-LG-021", ok, f"URL: {driver.current_url} | Thông báo: '{err}' | Lỗi 500={is_500}")

        # TC-LG-022: Kiểm tra giao diện
        open_login(driver)
        u_el = driver.find_element(By.CSS_SELECTOR, "[data-testid='login-username']")
        p_el = driver.find_element(By.CSS_SELECTOR, "[data-testid='login-password']")
        cb_el = driver.find_element(By.CSS_SELECTOR, "input[name='remember']")
        btn_el = driver.find_element(By.CSS_SELECTOR, "[data-testid='login-submit']")
        p_type = p_el.get_attribute("type")
        ok = u_el.is_displayed() and p_el.is_displayed() and (p_type == "password") and cb_el.is_displayed() and btn_el.is_displayed()
        record("TC-LG-022", ok, f"Đủ 4 phần tử giao diện; ô password type='{p_type}'")

        # TC-LG-023: Gửi form bằng phím Enter
        open_login(driver)
        submit_login(driver, VALID_USER, VALID_PASS, use_enter=True)
        ok = "/dashboard" in driver.current_url
        record("TC-LG-023", ok, f"Nhấn Enter -> URL: {driver.current_url}")

        # TC-LG-024: Mật khẩu không lộ sau khi đăng nhập sai
        secret_wrong = "BiMat123"
        open_login(driver)
        submit_login(driver, "sv003", secret_wrong)
        in_url = secret_wrong in driver.current_url
        in_html = secret_wrong in driver.page_source
        p_val = driver.find_element(By.CSS_SELECTOR, "[data-testid='login-password']").get_attribute("value") or ""
        ok = (not in_url) and (not in_html) and (secret_wrong not in p_val)
        record("TC-LG-024", ok, f"URL chứa pass={in_url}, HTML chứa pass={in_html}, ô input value='{p_val}'")

        # TC-LG-025: Mật khẩu không lộ sau khi đăng nhập đúng
        open_login(driver)
        submit_login(driver, VALID_USER, VALID_PASS)
        in_url = VALID_PASS in driver.current_url
        in_html = VALID_PASS in driver.page_source
        ok = ("/dashboard" in driver.current_url) and (not in_url) and (not in_html)
        record("TC-LG-025", ok, f"URL: {driver.current_url} | URL chứa pass={in_url}, HTML chứa pass={in_html}")

        # TC-LG-026: Có Ghi nhớ, đóng và mở lại trình duyệt (giữ cookie ghi nhớ, bỏ cookie phiên)
        open_login(driver)
        submit_login(driver, VALID_USER, VALID_PASS, remember=True)
        remember_cookies = [c for c in driver.get_cookies() if "remember_web" in c["name"]]
        driver.quit()
        driver = create_driver()
        driver.get(f"{BASE_URL}/login")
        driver.delete_all_cookies()
        for c in remember_cookies:
            cookie_to_add = {"name": c["name"], "value": c["value"], "path": c.get("path", "/")}
            driver.add_cookie(cookie_to_add)
        driver.get(f"{BASE_URL}/dashboard")
        time.sleep(0.8)
        ok = len(remember_cookies) > 0 and ("/dashboard" in driver.current_url)
        record(
            "TC-LG-026",
            ok,
            f"Số cookie ghi nhớ={len(remember_cookies)} | Sau khi mở lại trình duyệt vào /dashboard -> URL: {driver.current_url}",
        )

        # TC-LG-027: Không Ghi nhớ, đóng và mở lại trình duyệt
        open_login(driver)
        submit_login(driver, VALID_USER, VALID_PASS, remember=False)
        remember_cookies = [c for c in driver.get_cookies() if "remember_web" in c["name"]]
        driver.quit()
        driver = create_driver()
        driver.get(f"{BASE_URL}/dashboard")
        time.sleep(0.8)
        ok = (len(remember_cookies) == 0) and ("/login" in driver.current_url)
        record(
            "TC-LG-027",
            ok,
            f"Số cookie ghi nhớ={len(remember_cookies)} | Mở lại /dashboard -> bị chuyển về URL: {driver.current_url}",
        )

        # TC-LG-028: Có Ghi nhớ rồi Đăng xuất -> đóng/mở lại vẫn yêu cầu đăng nhập
        open_login(driver)
        submit_login(driver, VALID_USER, VALID_PASS, remember=True)
        logged_out = do_logout(driver)
        rem_after_logout = [c for c in driver.get_cookies() if "remember_web" in c["name"]]
        driver.quit()
        driver = create_driver()
        driver.get(f"{BASE_URL}/login")
        for c in rem_after_logout:
            driver.add_cookie({"name": c["name"], "value": c["value"], "path": c.get("path", "/")})
        driver.get(f"{BASE_URL}/dashboard")
        time.sleep(0.8)
        ok = logged_out and ("/login" in driver.current_url)
        record(
            "TC-LG-028",
            ok,
            f"Đăng xuất={logged_out} | Cookie ghi nhớ còn lại={len(rem_after_logout)} | Mở lại /dashboard -> URL: {driver.current_url}",
        )

        # TC-LG-029: Cookie ghi nhớ hết hiệu lực / bị xóa
        open_login(driver)
        submit_login(driver, VALID_USER, VALID_PASS, remember=True)
        driver.delete_all_cookies()
        driver.get(f"{BASE_URL}/dashboard")
        time.sleep(0.8)
        ok = "/login" in driver.current_url
        record("TC-LG-029", ok, f"Sau khi xóa hết cookie, mở /dashboard -> URL: {driver.current_url}")

    finally:
        try:
            driver.quit()
        except Exception:
            pass
        unlock_seed_users()

    # Xuất file CSV (UTF-8-BOM mở tiếng Việt chuẩn trên Excel & Google Sheets)
    fieldnames = ["TC ID", "Kết quả thực tế", "Trạng thái", "Bug ID", "Bằng chứng", "Người chạy", "Ngày chạy"]
    with open(OUTPUT_CSV, "w", newline="", encoding="utf-8-sig") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(results)

    passed_cnt = sum(1 for r in results if r["Trạng thái"] == "PASS")
    failed_cnt = sum(1 for r in results if r["Trạng thái"] == "FAIL")
    print("\n==============================================")
    print(f"HOAN TAT PHAN DANG NHAP: {passed_cnt} PASS / {failed_cnt} FAIL (Tong {len(results)}/29)")
    print(f"Anh bang chung da luu tai: {EVIDENCE_DIR}")
    print(f"File ket qua CSV da luu tai: {OUTPUT_CSV}")
    print("==============================================")


if __name__ == "__main__":
    main()

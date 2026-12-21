"""Selenium test for NASCON Eventsite home page.

Run with a Selenium standalone Chrome container:
  docker run -d --name selenium-chrome --network minikube --shm-size=2g selenium/standalone-chrome:latest
  docker run --rm --network container:selenium-chrome -v $PWD/tests/selenium:/tests \
    python:3.12-slim bash -c "pip install -q selenium && python /tests/test_home.py"
"""
import os

from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

BASE_URL = os.environ.get("BASE_URL", "http://192.168.49.2:30080")
SELENIUM_URL = os.environ.get("SELENIUM_URL", "http://localhost:4444/wd/hub")


def main():
    options = Options()
    options.add_argument("--headless=new")
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")

    driver = webdriver.Remote(command_executor=SELENIUM_URL, options=options)
    try:
        driver.get(BASE_URL)
        WebDriverWait(driver, 15).until(EC.title_contains("NASCON"))
        print(f"PASS: home page title is '{driver.title}'")

        sign_in = WebDriverWait(driver, 15).until(
            EC.visibility_of_element_located((By.XPATH, "//*[contains(text(),'Sign In')]"))
        )
        assert sign_in.is_displayed()
        print("PASS: Sign In button is visible")

        sign_up = driver.find_element(By.XPATH, "//*[contains(text(),'Sign Up')]")
        assert sign_up.is_displayed()
        print("PASS: Sign Up button is visible")

        print("Selenium tests: 3 passed")
    finally:
        driver.quit()


if __name__ == "__main__":
    main()

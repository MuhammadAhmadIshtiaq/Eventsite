const { test, expect } = require('@playwright/test');

test.describe('Eventsite - NASCON home page', () => {
  test('home page loads with correct title', async ({ page }) => {
    await page.goto('/');
    await expect(page).toHaveTitle(/NASCON/);
  });

  test('Sign In and Sign Up buttons are visible', async ({ page }) => {
    await page.goto('/');
    await expect(page.getByRole('button', { name: 'Sign In' }).first()).toBeVisible();
    await expect(page.getByRole('button', { name: 'Sign Up' }).first()).toBeVisible();
  });

  test('competitions section exists', async ({ page }) => {
    await page.goto('/');
    await expect(page.locator('#competitions')).toBeVisible();
  });
});

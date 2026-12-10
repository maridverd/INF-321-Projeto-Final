const { test, expect } = require("@playwright/test");
const { entrar, EMAIL } = require("./auxiliar");

test.describe("Login", () => {
  test("sem login, qualquer tela do app manda para o login", async ({ page }) => {
    await page.goto("/perfil");

    await expect(page).toHaveURL(/\/usuarios\/log-in/);
  });

  test("entra com e-mail e senha e chega na Home", async ({ page }) => {
    await entrar(page);

    await expect(page).toHaveURL("/");
    // a sidebar do app só existe para quem está logado
    await expect(page.getByRole("link", { name: "Amigos" })).toBeVisible();
  });

  test("senha errada não entra e mostra o erro", async ({ page }) => {
    await page.goto("/usuarios/log-in");

    await page.fill('#login_form_password input[name="usuario[email]"]', EMAIL);
    await page.fill('#login_form_password input[name="usuario[password]"]', "senha-errada-123");
    await page.click('#login_form_password button[type="submit"]');

    await expect(page).toHaveURL(/\/usuarios\/log-in/);
    await expect(page.locator("body")).toContainText("E-mail ou senha incorretos.");
  });

  test("depois de sair, volta a precisar de login", async ({ page }) => {
    await entrar(page);

    await page.goto("/perfil");
    await expect(page).toHaveURL("/perfil");

    // o botão Sair é um link com data-method="delete", disparado pelo phoenix_html
    await page.click('a[href="/usuarios/log-out"]');
    await page.waitForURL(/\/usuarios\/log-in/);

    await page.goto("/perfil");
    await expect(page).toHaveURL(/\/usuarios\/log-in/);
  });
});

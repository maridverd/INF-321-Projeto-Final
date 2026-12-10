const { test, expect } = require("@playwright/test");
const { entrar } = require("./auxiliar");

// "Ana Beatriz" / @anabeatriz vem do priv/repo/seeds.exs.
const NOME = "Ana Beatriz";

test.describe("Autocomplete de usuários na tela de Amigos", () => {
  test.beforeEach(async ({ page }) => {
    await entrar(page);
    await page.goto("/amigos");
  });

  test("digitando parte do nome, os usuários aparecem sem recarregar a página", async ({
    page,
  }) => {
    const campo = page.locator('form.amigos-busca input[name="q"]');
    const resultados = page.locator("#amigos-resultados");

    // antes de digitar, a lista está vazia
    await expect(resultados).not.toContainText(NOME);

    // digita letra por letra, como uma pessoa (é o que o debounce de 250ms trata)
    await campo.pressSequentially("ana", { delay: 80 });

    await expect(resultados).toContainText(NOME);
    await expect(resultados).toContainText("@anabeatriz");
  });

  test("o campo não perde o que foi digitado quando os resultados chegam", async ({ page }) => {
    const campo = page.locator('form.amigos-busca input[name="q"]');

    await campo.pressSequentially("ana", { delay: 80 });
    await expect(page.locator("#amigos-resultados")).toContainText(NOME);

    await expect(campo).toHaveValue("ana");
  });

  test("a URL acompanha a busca, então o F5 mostra os mesmos resultados", async ({ page }) => {
    const campo = page.locator('form.amigos-busca input[name="q"]');

    await campo.pressSequentially("ana", { delay: 80 });
    await expect(page.locator("#amigos-resultados")).toContainText(NOME);

    await expect(page).toHaveURL(/\/amigos\?q=ana/);

    await page.reload();
    await expect(page.locator("#amigos-resultados")).toContainText(NOME);
  });

  test("apagando o que foi digitado, a lista volta a ficar vazia", async ({ page }) => {
    const campo = page.locator('form.amigos-busca input[name="q"]');
    const resultados = page.locator("#amigos-resultados");

    await campo.pressSequentially("ana", { delay: 80 });
    await expect(resultados).toContainText(NOME);

    await campo.fill("");
    await expect(resultados).not.toContainText(NOME);
  });

  test("um termo sem resultado avisa que não encontrou ninguém", async ({ page }) => {
    const campo = page.locator('form.amigos-busca input[name="q"]');

    await campo.pressSequentially("zzzzzzzz", { delay: 40 });

    await expect(page.locator("#amigos-resultados")).toContainText("Ninguém encontrado");
  });

  test("dá para pedir amizade clicando no resultado da busca", async ({ page }) => {
    const campo = page.locator('form.amigos-busca input[name="q"]');
    const resultados = page.locator("#amigos-resultados");

    await campo.pressSequentially("ana", { delay: 80 });
    await expect(resultados).toContainText(NOME);

    const botao = resultados.getByRole("button", { name: "Adicionar" }).first();

    // se um teste anterior já mandou o pedido, o botão não está mais lá
    if (await botao.count()) {
      await botao.click();
      await expect(page.locator("#amigos-resultados")).toContainText("Pedido enviado");
    } else {
      await expect(resultados).toContainText(/Pedido enviado|Amigos/);
    }
  });
});

// Funções que mais de um teste usa.
// A senha e o e-mail são os do priv/repo/seeds.exs (ver README).
const EMAIL = "marina@email.com";
const SENHA = "wormboxd1234";

async function entrar(page, email = EMAIL, senha = SENHA) {
  await page.goto("/usuarios/log-in");

  await page.fill('#login_form_password input[name="usuario[email]"]', email);
  await page.fill('#login_form_password input[name="usuario[password]"]', senha);
  await page.click('#login_form_password button[type="submit"]');

  // o login manda para a Home
  await page.waitForURL("/");
}

module.exports = { entrar, EMAIL, SENHA };

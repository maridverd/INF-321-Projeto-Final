// Testes end-to-end (Playwright): abrem um navegador de verdade e usam o site
// como uma pessoa usaria. Rodam contra o servidor de desenvolvimento, com os
// dados do priv/repo/seeds.exs.
//
//   mix phx.server        (num terminal, se ainda não estiver rodando)
//   npx playwright test   (noutro terminal)
const { defineConfig, devices } = require("@playwright/test");

module.exports = defineConfig({
  testDir: "./e2e",
  // um por vez: os testes compartilham o banco de desenvolvimento
  workers: 1,
  timeout: 30_000,
  expect: { timeout: 10_000 },
  reporter: [["list"], ["html", { open: "never" }]],
  use: {
    baseURL: "http://localhost:4000",
    ...devices["Desktop Chrome"],
    // guarda vídeo e screenshot só do que falhar, para ajudar a depurar
    screenshot: "only-on-failure",
    video: "retain-on-failure",
  },
  // Se o servidor já estiver no ar, reaproveita; se não, sobe sozinho.
  webServer: {
    command: "mix phx.server",
    url: "http://localhost:4000",
    reuseExistingServer: true,
    timeout: 120_000,
  },
});

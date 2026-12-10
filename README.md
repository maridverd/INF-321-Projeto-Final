# wormboxd

Rede social de leitura (um "Letterboxd de livros") — projeto final da disciplina INF-321 (UFV).
Feito em **Elixir + Phoenix 1.8** com **controllers e templates HEEx** (sem LiveView) e banco **PostgreSQL** via **Ecto**.

O front foi feito primeiro em React; ele está em [`react-legacy/`](react-legacy/) como referência de layout e comportamento. Cada tela do React tem a sua versão em Phoenix (tabela [Telas](#telas)).

---

## Como rodar

Pré-requisitos: Erlang/OTP 29, Elixir 1.20 e PostgreSQL com usuário `postgres` / senha `postgres` (outra senha → ajuste `config/dev.exs`).

```powershell
mix setup          # dependências, esbuild, cria o banco, migra e roda os seeds
mix phx.server     # http://localhost:4000
```

**Login de teste:** `marina@email.com` / `wormboxd1234`.
Os 16 usuários da comunidade (quem escreveu as resenhas) usam a mesma senha, com e-mail `<username>@exemplo.com` (ex.: `anabeatriz@exemplo.com`).

| Comando | O que faz |
| --- | --- |
| `mix ecto.reset` | apaga o banco, cria de novo, migra e roda os seeds |
| `mix run priv/repo/seeds.exs` | só repopula (o seeds apaga tudo antes de inserir) |
| `iex.bat -S mix` | console com o app carregado (no PowerShell é `iex.bat`, não `iex`) |
| `mix phx.routes` | lista as rotas |

E-mails (link de acesso, troca de e-mail) não são enviados de verdade em desenvolvimento: aparecem em [`/dev/mailbox`](http://localhost:4000/dev/mailbox).

### Problemas comuns no Windows

- **`mix` não é reconhecido** no terminal do VS Code: feche o VS Code inteiro e abra de novo (ele só lê o PATH ao abrir).
- **`relação "usuarios" já existe`** ao migrar: sobrou um banco antigo → `mix ecto.reset` (com o servidor parado).
- **`FORMATTER ERROR` no log**: o Postgres manda mensagens em português e o logger não lê os acentos. No `psql`: `ALTER SYSTEM SET lc_messages = 'C'; SELECT pg_reload_conf();`
- **Aviso de symlinks**: rode o terminal como administrador uma vez e suba o servidor nele.

---

## Telas

| Tela (React) | Rota | Controller |
| --- | --- | --- |
| Login | `/usuarios/log-in` | `UsuarioSessionController` (phx.gen.auth) |
| Cadastro | `/usuarios/register` | `UsuarioRegistrationController` |
| Home | `/` | `HomeController` |
| "Ver todos" das prateleiras da Home | `/prateleiras/lendo-agora`, `/prateleiras/recomendados` | `PrateleiraController` |
| Livro | `/livros/:id` | `LivroController` |
| Autor | `/autores/:slug` (ex.: `/autores/clarice-lispector`) | `AutorController` |
| Perfil | `/perfil` | `PerfilController` |
| Pesquisa | `/pesquisa?q=...&genero=...` | `PesquisaController` |
| Configurações | `/configuracoes` | `ConfiguracoesController` |
| Estante (sem tela própria: botões do modal, da página do livro e do Perfil) | `POST/DELETE /livros/:id/estante`, `PUT /livros/:id/progresso` | `EstanteController` |
| Conta e senha (trocar e-mail/senha) | `/usuarios/settings` | `UsuarioSettingsController` (phx.gen.auth) |

Tudo exceto Login e Cadastro exige login; sem login, a pessoa é mandada para `/usuarios/log-in`.

**Modal do livro**: no React era um `useState`; aqui é a URL. Em Home, "Ver todos", Perfil, Pesquisa e na página do livro, `?livro=3` abre o modal e `?livro=3&avaliar=1` abre no modo avaliar (`WormboxdWeb.ModalLivro`). O formulário de avaliação faz `POST /livros/:id/avaliacao` e volta para a mesma tela.

---

## Estrutura do código

```
lib/
  wormboxd/                         # regras de negócio e banco (contextos do Ecto)
    contas.ex, contas/usuario.ex    #   usuários, login, cadastro e perfil
    catalogo.ex                     #   livros, autores, obras, gêneros, busca, recomendados, notas
    catalogo/imagens.ex             #   onde ficam as capas e fotos de autor (ver "Capas e fotos")
    estantes.ex                     #   estante do usuário (lendo / lido / quero ler)
    avaliacoes.ex                   #   notas e resenhas
  wormboxd_web/                     # parte web
    router.ex                       #   rotas
    modal_livro.ex                  #   abre o modal do livro pela URL
    components/layouts.ex           #   Layout (Sidebar + Header)
    components/componentes.ex       #   ícones, estrelas, cards, prateleira, modal, botão Voltar
    controllers/                    #   um controller + templates (pasta *_html/) por tela
assets/css/app.css                  # todo o CSS (os .css do React juntos + ajustes no fim)
assets/js/app.js                    # o JS: modal, estrelas, contadores, buscas recentes, telefone, foto
priv/repo/migrations/               # criação das tabelas
priv/repo/seeds.exs                 # dados de exemplo (vindos de react-legacy/src/data)
priv/repo/imagens.exs               # baixa as capas que faltam e atualiza capa/foto no banco
priv/static/images/capas/           # capas dos livros (vão para o git)
priv/static/images/autores/         # fotos dos autores (vão para o git)
```

Regra do grupo: **controller não fala com o `Repo` direto** — toda consulta é uma função de um contexto (`Catalogo`, `Avaliacoes`...), e o controller só chama essa função.

---

## Banco de dados

9 tabelas. Todas têm `id` e `inserted_at`/`updated_at`, exceto `livro_generos` (tabela de ligação, sem id próprio).

```mermaid
erDiagram
  USUARIOS ||--o{ USUARIOS_TOKENS : "tem sessões"
  USUARIOS ||--o{ ESTANTE : "guarda"
  LIVROS ||--o{ ESTANTE : "está em"
  USUARIOS ||--o{ AVALIACOES : "escreve"
  LIVROS ||--o{ AVALIACOES : "recebe"
  AUTORES ||--o{ LIVROS : "escreveu"
  AUTORES ||--o{ OBRAS : "outras obras"
  LIVROS ||--o{ LIVRO_GENEROS : ""
  GENEROS ||--o{ LIVRO_GENEROS : ""
  USUARIOS {
    bigint id PK
    citext email UK
    string hashed_password
    string nome
    string username UK
    string telefone
    text bio
    string foto
  }
  USUARIOS_TOKENS {
    bigint id PK
    bigint usuario_id FK
    binary token
    string context
  }
  AUTORES {
    bigint id PK
    string slug UK
    string nome UK
    string foto
    string ocupacao
    date nascimento
    string local
    date falecimento
    text bio
  }
  OBRAS {
    bigint id PK
    bigint autor_id FK
    string titulo
    integer ano
  }
  LIVROS {
    bigint id PK
    string titulo
    text sinopse
    string capa
    integer ano
    integer paginas
    bigint autor_id FK
  }
  GENEROS {
    bigint id PK
    string nome UK
  }
  LIVRO_GENEROS {
    bigint livro_id PK, FK
    bigint genero_id PK, FK
  }
  ESTANTE {
    bigint id PK
    bigint usuario_id FK
    bigint livro_id FK
    string status
    integer progresso
  }
  AVALIACOES {
    bigint id PK
    bigint usuario_id FK
    bigint livro_id FK
    float nota
    text resenha
  }
```

| Tabela | Para que serve | Regras importantes |
| --- | --- | --- |
| `usuarios` | conta + perfil | `email` e `username` únicos; `nome` e `username` obrigatórios; `telefone` só com dígitos; `foto` guarda o **caminho** do arquivo; senha com no mínimo 12 caracteres |
| `usuarios_tokens` | sessões e links de acesso (phx.gen.auth) | não mexer |
| `autores` | página do autor | `slug` (vai na URL) e `nome` únicos; o slug é gerado do nome se não for informado |
| `obras` | "Outras obras" do autor (fora do catálogo) | apagadas junto com o autor |
| `livros` | catálogo | `titulo` e `autor_id` obrigatórios; `paginas > 0`; não dá para apagar autor que ainda tem livros (`RESTRICT`) |
| `generos` | os 12 gêneros da Pesquisa | `nome` único |
| `livro_generos` | ligação N:N livro ↔ gênero | chave = o par (`livro_id`, `genero_id`) |
| `estante` | livros de cada usuário | `status` ∈ `lendo`, `lido`, `quero_ler`; `progresso` de 0 a 100 (opcional); um livro uma vez por usuário |
| `avaliacoes` | nota e resenha | `nota` de 0,5 a 5, de meia em meia (`CHECK` no banco); uma avaliação por usuário e livro |

Apagar um usuário apaga junto a estante e as avaliações dele (`ON DELETE CASCADE`).

**O que não é tabela** (é consulta):

| Na tela | Função |
| --- | --- |
| "Lendo Agora" (Home e Perfil), "Quero ler" | `Estantes.itens_por_status/3`, `Estantes.livros_por_status/3` (3º argumento = limite; `nil` = todos) |
| "Recomendados" / "Sugestões": maior média que o usuário não tem na estante | `Catalogo.recomendados/2` (2º argumento = limite, padrão 10; `nil` = todos) |
| Média, total e distribuição das notas (página do livro) | `Catalogo.resumo_notas/1` |
| Avaliações e nota média do autor | `Catalogo.resumo_autor/1` |
| Busca por título/autor e gênero | `Catalogo.buscar_livros/2` |
| Estatísticas do Perfil, "Livros lidos" | calculadas no `PerfilController` |
| Buscas recentes | ficam no navegador (`localStorage`), como no React; entram ao apertar Enter |

### Mudando o banco

1. Nunca edite uma migration que já foi para o GitHub — crie outra: `mix ecto.gen.migration nome_da_mudanca`.
2. Atualize o schema (`lib/wormboxd/.../*.ex`) e o changeset.
3. Se precisar de dados, atualize o `priv/repo/seeds.exs`.
4. Quem puxar a mudança roda `mix ecto.migrate` (ou `mix ecto.reset`).

### Capas e fotos de autor

As imagens são arquivos do projeto; o banco guarda só o caminho (`livros.capa`, `autores.foto`). O nome do arquivo é o título do livro ou o slug do autor, sem acentos, em minúsculas e com hífens (`.jpg`, `.jpeg`, `.png` ou `.webp`):

| Pasta | Exemplo |
| --- | --- |
| `priv/static/images/capas/` | `a-hora-da-estrela.jpg`, `memorias-postumas-de-bras-cubas.jpg`, `the-stranger.jpg` |
| `priv/static/images/autores/` | `clarice-lispector.jpg`, `machado-de-assis.jpg` (o mesmo slug da URL `/autores/...`) |

```bash
mix run priv/repo/imagens.exs   # baixa da Open Library as capas que faltam e atualiza o banco
```

O script não apaga nada nem sobrescreve arquivos: para trocar uma capa, substitua o arquivo e rode de novo. Fotos de autor não são baixadas: coloque o arquivo na pasta e rode o script (ou `mix run priv/repo/seeds.exs`, que também lê as pastas). Livro sem capa mostra o fundo bege, e autor sem foto mostra o avatar padrão.

Para adicionar um livro ou autor novo com imagem: coloque o arquivo com o nome certo e cadastre normalmente no `seeds.exs`.

---

## O que já está pronto

- [x] Todas as telas do React: Login, Cadastro, Home, Livro, Autor, Perfil, Pesquisa e Configurações
- [x] Login com senha, link de acesso por e-mail ("Esqueci minha senha"), trocar e-mail e senha
- [x] Avaliar livro (estrelas de meia em meia + resenha) salvando no banco, pelo modal
- [x] Editar perfil com upload de foto
- [x] Estante: botões Lendo / Lido / Quero ler / Remover (modal e página do livro) e progresso de leitura no Perfil (`EstanteController`)
- [x] Banco com as 9 tabelas, restrições e seeds com os dados do React
- [x] **"Ver todos"** das prateleiras da Home: a Home mostra até 10 livros por prateleira e o link abre a prateleira inteira em grade (`PrateleiraController`), com o modal do livro funcionando lá também
- [x] **Busca enquanto digita** na Pesquisa: o `app.js` pede `/pesquisa?q=...` ao servidor 250 ms depois da última letra e troca só o conteúdo da tela (sem recarregar e sem LiveView); nas outras telas, clicar na barra leva para a Pesquisa, como no React
- [x] **Capas e fotos de autor** em `priv/static/images/` (ver [Capas e fotos de autor](#capas-e-fotos-de-autor))

- [x] **Amigos**: tela `/amigos` com busca de usuários **enquanto digita**, pedir / aceitar / recusar / desfazer amizade e perfil de outra pessoa em `/perfil/:username` (`AmizadeController`, contexto `Amizades`)
- [x] **Notificações**: sino no header com contador, modal com as 5 mais recentes e tela `/notificacoes` (`NotificacaoController`, contexto `Notificacoes`); as telas de amizade se atualizam sozinhas via PubSub (`Atualizacoes`)
- [x] **Testes**: suíte ExUnit + testes end-to-end em Playwright (ver [Testes](#testes))

## Testes

Duas suítes, com papéis diferentes.

### ExUnit (back-end)

```bash
mix test                          # a suíte toda
mix test test/wormboxd/amizades_test.exs      # um arquivo
mix test --failed                 # só o que falhou na última vez
mix precommit                     # compila sem warnings, formata e roda os testes
```

Não precisa de banco de teste pronto: o alias `test` do `mix.exs` já cria e migra o `wormboxd_test` antes de rodar. Cada teste roda dentro de uma transação que é desfeita no fim (sandbox do Ecto), então eles não sujam o banco nem interferem um no outro.

| Arquivo | O que cobre |
| --- | --- |
| `test/wormboxd/amizades_test.exs` | pedir, aceitar, remover amizade; `status_com/2`; notificação do pedido e do aceite |
| `test/wormboxd/catalogo_test.exs` | livros, autores, busca, recomendados, resumo de notas |
| `test/wormboxd/contas_test.exs` | cadastro, login por senha e por link, troca de e-mail e senha |
| `test/wormboxd/estantes_test.exs`, `avaliacoes_test.exs` | estante e avaliações |
| `test/wormboxd_web/controllers/amizade_controller_test.exs` | tela `/amigos` e o endpoint `/amigos/sugestoes` do autocomplete |
| `test/wormboxd_web/usuario_auth_test.exs` | o plug de autenticação e o escopo |

**Nota para quem for mexer nas fixtures:** o `phx.gen.auth` foi gerado no modo *magic link*, em que a pessoa se cadastra **sem** senha. O grupo mudou o `registration_changeset/3` para exigir senha (como no React), e aí o `Contas.login_usuario_by_magic_link/1` passa a recusar o login — ele barra, de propósito, contas não confirmadas que já têm senha (proteção contra *session fixation*). Por isso o `unconfirmed_usuario_fixture/1` zera o `hashed_password` depois de cadastrar: é o que mantém o cenário que os testes gerados esperam. Ver a seção "Mixing magic link and password registration" de `mix help phx.gen.auth`.

### Playwright (end-to-end)

O ExUnit não executa o `assets/js/app.js`, então os fluxos que dependem de JavaScript — o autocomplete da Pesquisa e o da tela de Amigos, o modal do livro — são testados num navegador de verdade.

```bash
npm install                       # só na primeira vez
npx playwright install chromium   # só na primeira vez
npx playwright test               # roda os testes
npx playwright test --ui          # modo interativo, bom para depurar
npx playwright show-report        # relatório do último run
```

Os testes e2e rodam contra o servidor de **desenvolvimento** e os dados do `priv/repo/seeds.exs` (o `playwright.config.js` sobe o `mix phx.server` sozinho, ou reaproveita um que já esteja no ar). Eles entram como `marina@email.com`. Diferente do ExUnit, **eles escrevem no banco de desenvolvimento** — se algum deixar estado estranho, `mix ecto.reset` volta ao começo.

| Arquivo | O que cobre |
| --- | --- |
| `e2e/login.spec.js` | login, senha errada, redirecionamento sem login, logout |
| `e2e/amigos.spec.js` | autocomplete de usuários: debounce, resultados, URL acompanhando a busca, pedir amizade |

## Fluxo de trabalho no git

```powershell
git pull                          # antes de começar
git checkout -b minha-tarefa      # uma branch por tarefa
# ... trabalha, testa com mix phx.server ...
git add -A
git commit -m "Descreve o que mudou"
git push -u origin minha-tarefa   # e abre um Pull Request
```
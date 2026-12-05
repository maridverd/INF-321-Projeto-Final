// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/wormboxd"
import topbar from "../vendor/topbar"

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...colocatedHooks},
})

// Show progress bar on live navigation and form submits
topbar.config({barColors: {0: "#29d"}, shadowColor: "rgba(0, 0, 0, .3)"})
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({detail: reloader}) => {
    // Enable server log streaming to client.
    // Disable with reloader.disableServerLogs()
    reloader.enableServerLogs()

    // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
    //
    //   * click with "c" key pressed to open at caller location
    //   * click with "d" key pressed to open at function component definition location
    let keyDown
    window.addEventListener("keydown", e => keyDown = e.key)
    window.addEventListener("keyup", _e => keyDown = null)
    window.addEventListener("click", e => {
      if(keyDown === "c"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtCaller(e.target)
      } else if(keyDown === "d"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtDef(e.target)
      }
    }, true)

    window.liveReloader = reloader
  })
}


// ==================================================================
//  wormboxd — o que no React era estado/efeito e precisa rodar no
//  navegador. Dados, validação e salvar ficam no servidor.
// ==================================================================

// ---------- Modal do livro: fecha com Esc ou clicando fora (BookModal.jsx) ----------
const overlay = document.getElementById("modal-overlay")
if (overlay) {
  const fechar = () => { window.location.href = overlay.dataset.fechar || "/" }
  document.addEventListener("keydown", (e) => { if (e.key === "Escape") fechar() })
  overlay.addEventListener("mousedown", (e) => { if (e.target === overlay) fechar() })
  overlay.querySelector(".modal")?.focus()
}

// ---------- Estrelas clicáveis, de meia em meia (StarRating.jsx) ----------
const formatarNota = (n) => n.toLocaleString("pt-BR", {minimumFractionDigits: n % 1 ? 1 : 0})

document.querySelectorAll("[data-star-input]").forEach((stars) => {
  const input = document.getElementById(stars.dataset.starInput)
  const texto = document.getElementById(stars.dataset.score)
  const enviar = stars.closest("form")?.querySelector("[type=submit]")
  let valor = parseFloat(input.value) || 0

  const pintar = (v) => {
    stars.querySelectorAll(".star-fill").forEach((fill, i) => {
      fill.style.width = `${Math.max(0, Math.min(1, v - i)) * 100}%`
    })
  }

  const definir = (v) => {
    valor = v
    input.value = v > 0 ? v : ""
    stars.setAttribute("aria-valuenow", v)
    stars.setAttribute("aria-valuetext", `${formatarNota(v)} de 5 estrelas`)
    if (texto) texto.textContent = v > 0 ? formatarNota(v) : "—"
    if (enviar) enviar.disabled = v === 0
    pintar(v)
  }

  // Metade esquerda da estrela vale ".5", a direita vale inteiro
  const valorNoPonteiro = (e, star) => {
    const {left, width} = star.getBoundingClientRect()
    const i = Number(star.dataset.index)
    return e.clientX - left < width / 2 ? i + 0.5 : i + 1
  }

  stars.querySelectorAll(".star").forEach((star) => {
    star.addEventListener("mousemove", (e) => pintar(valorNoPonteiro(e, star)))
    star.addEventListener("click", (e) => {
      const v = valorNoPonteiro(e, star)
      definir(v === valor ? 0 : v) // clicar de novo no valor atual zera
    })
  })
  stars.addEventListener("mouseleave", () => pintar(valor))

  // Teclado: setas diminuem/aumentam meia estrela
  stars.addEventListener("keydown", (e) => {
    if (["ArrowRight", "ArrowUp"].includes(e.key)) { e.preventDefault(); definir(Math.min(5, valor + 0.5)) }
    if (["ArrowLeft", "ArrowDown"].includes(e.key)) { e.preventDefault(); definir(Math.max(0, valor - 0.5)) }
  })
})

// ---------- Contadores de caracteres (resenha e bio) ----------
document.querySelectorAll("[data-contador]").forEach((contador) => {
  const campo = document.getElementById(contador.dataset.contador)
  if (!campo) return
  const atualizar = () => { contador.textContent = `${campo.value.length}/${campo.maxLength}` }
  campo.addEventListener("input", atualizar)
  atualizar()
})

// ---------- Botão Voltar (BackButton.jsx): volta no histórico, se houver ----------
document.querySelectorAll("[data-voltar]").forEach((botao) => {
  botao.addEventListener("click", (e) => {
    if (window.history.length > 1 && document.referrer.startsWith(window.location.origin)) {
      e.preventDefault()
      window.history.back()
    }
  })
})

// ---------- Buscas recentes (buscasRecentes.js), guardadas no navegador ----------
const CHAVE_RECENTES = "buscas-recentes"
const lerRecentes = () => { try { return JSON.parse(localStorage.getItem(CHAVE_RECENTES)) ?? [] } catch { return [] } }
const salvarRecente = (texto) => {
  const busca = texto.trim()
  if (!busca) return
  const lista = [busca, ...lerRecentes().filter((r) => r !== busca)].slice(0, 6)
  try { localStorage.setItem(CHAVE_RECENTES, JSON.stringify(lista)) } catch { /* sem armazenamento */ }
}

// Chips das buscas recentes na tela inicial da Pesquisa. É uma função porque
// a busca enquanto digita troca a tela inteira e eles precisam ser refeitos.
const montarRecentes = () => {
  const secaoRecentes = document.getElementById("buscas-recentes")
  if (!secaoRecentes) return
  const lista = secaoRecentes.querySelector("[data-lista-recentes]")
  const recentes = lerRecentes()
  recentes.forEach((r) => {
    const chip = document.createElement("a")
    chip.className = "genre-chip recent"
    chip.href = `/pesquisa?${new URLSearchParams({q: r})}`
    chip.textContent = r
    lista.appendChild(chip)
  })
  secaoRecentes.hidden = recentes.length === 0
  secaoRecentes.querySelector("[data-limpar-recentes]")?.addEventListener("click", () => {
    try { localStorage.removeItem(CHAVE_RECENTES) } catch { /* ignora */ }
    secaoRecentes.hidden = true
  })
}
montarRecentes()

// ---------- Barra de pesquisa do Header ----------
// Enquanto a pessoa digita, aparece embaixo da barra um painel com os livros mais
// próximos (capa + título), sem sair da tela atual. Enter leva para /pesquisa com
// todos os resultados. Sem JS, continua funcionando pelo Enter (GET /pesquisa).
const formBusca = document.querySelector("form[data-busca]")
const campoBusca = formBusca?.querySelector("input[name=q]")
const painelBusca = formBusca?.querySelector("[data-sugestoes]")
const naPesquisa = window.location.pathname === "/pesquisa"

// URL da pesquisa com o texto digitado, mantendo o filtro de gênero (sem o modal)
const urlPesquisa = (texto) => {
  const params = new URLSearchParams(naPesquisa ? window.location.search : "")
  params.delete("livro")
  params.delete("avaliar")
  if (texto.trim()) params.set("q", texto.trim())
  else params.delete("q")
  const query = params.toString()
  return query ? `/pesquisa?${query}` : "/pesquisa"
}

if (formBusca && campoBusca && painelBusca) {
  let espera
  let pedidoEmAndamento
  let ativa = -1 // sugestão destacada pelas setas (-1 = nenhuma)

  const itens = () => [...painelBusca.querySelectorAll("[data-sugestao]")]

  const abrir = () => {
    painelBusca.hidden = false
    campoBusca.setAttribute("aria-expanded", "true")
  }

  const fechar = () => {
    painelBusca.hidden = true
    campoBusca.setAttribute("aria-expanded", "false")
    ativa = -1
  }

  const destacar = (indice) => {
    const lista = itens()
    if (lista.length === 0) return
    ativa = (indice + lista.length) % lista.length // dá a volta nas pontas
    lista.forEach((item, i) => item.classList.toggle("ativa", i === ativa))
    lista[ativa].scrollIntoView({block: "nearest"})
  }

  const buscarSugestoes = async () => {
    const texto = campoBusca.value.trim()
    if (!texto) { fechar(); return }

    pedidoEmAndamento?.abort() // a resposta de uma letra antiga não pode chegar depois da nova
    pedidoEmAndamento = new AbortController()

    try {
      const resposta = await fetch(`/pesquisa/sugestoes?${new URLSearchParams({q: texto})}`, {
        signal: pedidoEmAndamento.signal,
      })
      // sessão expirada vira redirect para o login: não mostra nada
      if (!resposta.ok || resposta.redirected) { fechar(); return }
      painelBusca.innerHTML = await resposta.text()
      ativa = -1
      abrir()
    } catch (erro) {
      if (erro.name !== "AbortError") fechar()
    }
  }

  // espera 200ms depois da última letra para não pedir a cada tecla
  campoBusca.addEventListener("input", () => {
    clearTimeout(espera)
    espera = setTimeout(buscarSugestoes, 200)
  })

  // voltar ao campo com texto reabre as sugestões
  campoBusca.addEventListener("focus", () => {
    if (campoBusca.value.trim() && painelBusca.innerHTML) abrir()
  })

  campoBusca.addEventListener("keydown", (e) => {
    if (e.key === "ArrowDown") { e.preventDefault(); if (painelBusca.hidden) buscarSugestoes(); else destacar(ativa + 1) }
    else if (e.key === "ArrowUp") { e.preventDefault(); destacar(ativa - 1) }
    else if (e.key === "Escape") { fechar() }
  })

  // Enter: com uma sugestão destacada, abre ela; senão, vai para a Pesquisa completa
  formBusca.addEventListener("submit", (e) => {
    e.preventDefault()
    const destacada = !painelBusca.hidden && itens()[ativa]
    if (destacada) { window.location.href = destacada.href; return }

    const texto = campoBusca.value
    if (!texto.trim() && !naPesquisa) return
    salvarRecente(texto)
    window.location.href = urlPesquisa(texto)
  })

  // clicar fora da barra fecha o painel
  document.addEventListener("click", (e) => {
    if (!formBusca.contains(e.target)) fechar()
  })

  // Na Pesquisa: cursor no fim do campo, pronto para digitar (se o modal não estiver aberto)
  if (naPesquisa && !overlay) {
    campoBusca.focus()
    campoBusca.setSelectionRange(campoBusca.value.length, campoBusca.value.length)
  }
}

const formAmigos = document.querySelector("form.amigos-busca")
const campoAmigos = formAmigos?.querySelector("input[name=q]")
const resultadosAmigos = document.getElementById("amigos-resultados")

if (formAmigos && campoAmigos && resultadosAmigos) {
  let esperaAmigos
  let pedidoAmigos

  const buscarUsuarios = async () => {
    const texto = campoAmigos.value.trim()

    pedidoAmigos?.abort() // a resposta de uma letra antiga não pode chegar depois da nova
    pedidoAmigos = new AbortController()

    try {
      const resposta = await fetch(`/amigos/sugestoes?${new URLSearchParams({q: texto})}`, {
        signal: pedidoAmigos.signal,
      })
      // sessão expirada vira redirect para o login: deixa a tela como está
      if (!resposta.ok || resposta.redirected) return
      resultadosAmigos.innerHTML = await resposta.text()

      // deixa a URL igual à busca: F5, voltar e as atualizações em tempo real
      // (data-atualiza="amizades") continuam mostrando os mesmos resultados
      const busca = texto ? `/amigos?${new URLSearchParams({q: texto})}` : "/amigos"
      history.replaceState(null, "", busca)
    } catch (erro) {
      // AbortError é esperado: a letra seguinte cancelou esta busca
    }
  }

  // espera 250ms depois da última letra para não pedir a cada tecla
  campoAmigos.addEventListener("input", () => {
    clearTimeout(esperaAmigos)
    esperaAmigos = setTimeout(buscarUsuarios, 250)
  })

  // Enter busca na hora, sem recarregar a página
  formAmigos.addEventListener("submit", (e) => {
    e.preventDefault()
    clearTimeout(esperaAmigos)
    buscarUsuarios()
  })
}

// ---------- Login e Cadastro ----------
// Mostrar/esconder a senha (o olho do Input.Password do antd)
document.querySelectorAll("[data-mostrar-senha]").forEach((botao) => {
  botao.addEventListener("click", () => {
    const campo = botao.parentElement.querySelector("input")
    campo.type = campo.type === "password" ? "text" : "password"
  })
})

// Telefone formatado enquanto digita: (31) 99999-9999
const formatarTelefone = (valor = "") => {
  const n = valor.replace(/\D/g, "").slice(0, 11)
  if (n.length <= 2) return n
  if (n.length <= 6) return `(${n.slice(0, 2)}) ${n.slice(2)}`
  if (n.length <= 10) return `(${n.slice(0, 2)}) ${n.slice(2, 6)}-${n.slice(6)}`
  return `(${n.slice(0, 2)}) ${n.slice(2, 7)}-${n.slice(7)}`
}
document.querySelectorAll("[data-telefone]").forEach((campo) => {
  campo.value = formatarTelefone(campo.value)
  campo.addEventListener("input", () => { campo.value = formatarTelefone(campo.value) })
})

// ---------- Configurações ----------
const formConfig = document.getElementById("form-configuracoes")
if (formConfig) {
  // Botões só habilitam depois que algo mudou (o "alterado" do React)
  const habilitar = () => {
    formConfig.querySelectorAll("[data-requer-alteracao]").forEach((b) => { b.disabled = false })
    formConfig.querySelector(".saved-msg")?.remove()
  }
  formConfig.addEventListener("input", habilitar)
  formConfig.addEventListener("change", habilitar)

  // Cancelar = recarregar com os dados salvos
  formConfig.querySelectorAll("button[data-href]").forEach((b) => {
    b.addEventListener("click", () => { window.location.href = b.dataset.href })
  })

  // Foto: o botão abre o seletor e mostramos uma prévia local antes de salvar
  const inputFoto = document.getElementById("arquivo-foto")
  const preview = document.getElementById("foto-preview")
  document.getElementById("btn-alterar-foto")?.addEventListener("click", () => inputFoto.click())
  inputFoto?.addEventListener("change", () => {
    const arquivo = inputFoto.files?.[0]
    if (arquivo && arquivo.type.startsWith("image/")) preview.src = URL.createObjectURL(arquivo)
  })

  // O nome de usuário não aceita espaços (igual ao replace do React)
  const username = document.getElementById("usuario_username")
  username?.addEventListener("input", () => { username.value = username.value.replace(/\s/g, "") })
}

// ---------- Mensagens flash somem sozinhas depois de 4s ----------
document.querySelectorAll(".flash").forEach((flash) => {
  setTimeout(() => {
    flash.style.transition = "opacity .3s"
    flash.style.opacity = "0"
    setTimeout(() => flash.remove(), 300)
  }, 4000)
})
// ---------- Modal de notificações (<details> do sino): fecha ao clicar fora ou com Esc ----------
// Busca o sino a cada evento (e não uma vez só) porque o tempo real troca o elemento.
document.addEventListener("click", (e) => {
  const notif = document.querySelector("[data-notificacoes]")
  if (notif?.open && !notif.contains(e.target)) notif.open = false
})
document.addEventListener("keydown", (e) => {
  const notif = document.querySelector("[data-notificacoes]")
  if (e.key === "Escape" && notif?.open) {
    notif.open = false
    notif.querySelector("summary").focus()
  }
})

// ---------- Tempo real: canal do usuário (WormboxdWeb.UsuarioChannel) ----------
// O servidor avisa "o assunto X mudou" (notificacoes, amizades). Aqui a página atual
// é buscada de novo em segundo plano e só as regiões com data-atualiza="X" são
// trocadas — sem recarregar, sem perder a rolagem nem o que está sendo digitado.
const metaSocket = document.querySelector("meta[name='usuario-socket']")
if (metaSocket) {
  const assuntosPendentes = new Set()
  let espera = null

  const atualizarRegioes = async () => {
    const assuntos = [...assuntosPendentes]
    assuntosPendentes.clear()

    const seletor = assuntos.map((a) => `[data-atualiza~="${a}"][id]`).join(",")
    if (!document.querySelector(seletor)) return

    try {
      const resposta = await fetch(location.href)
      if (!resposta.ok) return
      const nova = new DOMParser().parseFromString(await resposta.text(), "text/html")

      document.querySelectorAll(seletor).forEach((antiga) => {
        const substituta = nova.getElementById(antiga.id)
        if (!substituta) return
        // o modal do sino continua aberto se estava aberto
        if (antiga.tagName === "DETAILS") substituta.open = antiga.open
        antiga.replaceWith(substituta)
      })
    } catch (_) {
      // sem conexão: a próxima atualização ou um F5 resolve
    }
  }

  // Uma ação costuma gerar mais de um aviso ao mesmo tempo (pedir amizade avisa
  // "amizades" e "notificacoes"): junta tudo que chegar em 150ms numa busca só.
  const agendar = (assunto) => {
    assuntosPendentes.add(assunto)
    clearTimeout(espera)
    espera = setTimeout(atualizarRegioes, 150)
  }

  const socket = new Socket("/socket", {params: {token: metaSocket.content}})
  socket.connect()

  const canal = socket.channel(`usuario:${metaSocket.dataset.usuarioId}`)
  canal.on("atualizacao", ({assunto}) => agendar(assunto))
  canal.join()
}

# Popula o banco com os dados do front em React (react-legacy/src/data).
#
#     mix run priv/repo/seeds.exs
#
# Pode rodar quantas vezes quiser: apaga tudo antes de inserir de novo.
# Para recomeçar do zero (apaga o banco, migra e roda este arquivo): mix ecto.reset
#
# Todos os usuários têm a senha "wormboxd1234" e já estão confirmados.
# Login principal: marina@email.com

alias Wormboxd.Repo
alias Wormboxd.Contas.{Usuario, UsuarioToken}
alias Wormboxd.Catalogo.{Autor, Obra, Livro, Genero, Imagens}
alias Wormboxd.Estantes.ItemEstante
alias Wormboxd.Avaliacoes.Avaliacao

# ---------- Limpa (na ordem inversa das dependências) ----------
Repo.delete_all(Avaliacao)
Repo.delete_all(ItemEstante)
Repo.delete_all("livro_generos")
Repo.delete_all(Livro)
Repo.delete_all(Obra)
Repo.delete_all(Autor)
Repo.delete_all(Genero)
Repo.delete_all(UsuarioToken)
Repo.delete_all(Usuario)

agora = DateTime.utc_now(:second)
senha = Pbkdf2.hash_pwd_salt("wormboxd1234")

# ---------- Gêneros (os 12 da tela Pesquisa) ----------
generos =
  for nome <- [
        "Romance",
        "Fantasia",
        "Ficção científica",
        "Suspense",
        "Terror",
        "Clássicos",
        "Biografia",
        "Autoajuda",
        "Poesia",
        "HQs e mangás",
        "Infantojuvenil",
        "História"
      ],
      into: %{} do
    {nome, Repo.insert!(%Genero{nome: nome})}
  end

# ---------- Autores (autores.js) e outras obras ----------
# A foto vem de priv/static/images/autores/<slug>.jpg, se o arquivo existir
autores = [
  %{
    slug: "jeff-kinney",
    nome: "Jeff Kinney",
    ocupacao: "Autor, cartunista e designer de jogos",
    nascimento: ~D[1971-02-19],
    local: "Fort Washington, Estados Unidos",
    falecimento: nil,
    bio:
      "Autor, cartunista e designer de jogos norte-americano, criador da série Diário de um Banana. O personagem Greg Heffley nasceu em 1998 como um rascunho no caderno de Kinney, foi publicado na internet a partir de 2004 e chegou às livrarias em 2007, tornando-se um fenômeno mundial da literatura infantojuvenil.",
    obras: [
      {"Diário de um Banana 2: Rodrick é o Cara", 2008},
      {"Diário de um Banana 3: A Gota D'Água", 2009},
      {"Diário de um Banana 4: Dias de Cão", 2009}
    ]
  },
  %{
    slug: "clarice-lispector",
    nome: "Clarice Lispector",
    ocupacao: "Escritora e jornalista",
    nascimento: ~D[1920-12-10],
    local: "Chechelnyk, Ucrânia",
    falecimento: ~D[1977-12-09],
    bio:
      "Escritora e jornalista brasileira nascida na Ucrânia, chegou ao Brasil ainda bebê e passou a infância em Recife. Estreou em 1943 com Perto do Coração Selvagem e ficou conhecida pela prosa introspectiva, voltada à vida interior dos personagens. A Hora da Estrela foi publicada em 1977, pouco antes de sua morte, no Rio de Janeiro.",
    obras: [
      {"Perto do Coração Selvagem", 1943},
      {"Laços de Família", 1960},
      {"A Maçã no Escuro", 1961},
      {"A Paixão Segundo G.H.", 1964},
      {"Felicidade Clandestina", 1971},
      {"Água Viva", 1973}
    ]
  },
  %{
    slug: "machado-de-assis",
    nome: "Machado de Assis",
    ocupacao: "Escritor",
    nascimento: ~D[1839-06-21],
    local: "Rio de Janeiro, Brasil",
    falecimento: ~D[1908-09-29],
    bio:
      "Escritor carioca, considerado um dos maiores nomes da literatura brasileira e fundador e primeiro presidente da Academia Brasileira de Letras. Escreveu romances, contos, crônicas, poesia e teatro, e é associado ao Realismo no Brasil, com obras como Memórias Póstumas de Brás Cubas, Dom Casmurro e O Alienista.",
    obras: [
      {"Helena", 1876},
      {"Iaiá Garcia", 1878},
      {"Quincas Borba", 1891},
      {"Dom Casmurro", 1899},
      {"Esaú e Jacó", 1904},
      {"Memorial de Aires", 1908}
    ]
  },
  %{
    slug: "albert-camus",
    nome: "Albert Camus",
    ocupacao: "Escritor, filósofo e jornalista",
    nascimento: ~D[1913-11-07],
    local: "Mondovi (atual Dréan), Argélia",
    falecimento: ~D[1960-01-04],
    bio:
      "Escritor, filósofo e jornalista franco-argelino, nascido na Argélia francesa. Ligado à filosofia do absurdo e à reflexão sobre a condição humana, publicou O Estrangeiro em 1942 e recebeu o Nobel de Literatura em 1957. Morreu em 1960, em um acidente de carro na França.",
    obras: [
      {"O Mito de Sísifo", 1942},
      {"A Peste", 1947},
      {"O Homem Revoltado", 1951},
      {"A Queda", 1956}
    ]
  },
  %{
    slug: "stephenie-meyer",
    nome: "Stephenie Meyer",
    ocupacao: "Escritora",
    nascimento: ~D[1973-12-24],
    local: "Hartford, Estados Unidos",
    falecimento: nil,
    bio:
      "Escritora norte-americana, criadora da saga Crepúsculo. O primeiro livro foi publicado em 2005 e virou um sucesso mundial de romance jovem-adulto com elementos de fantasia, depois adaptado para o cinema.",
    obras: [
      {"Lua Nova", 2006},
      {"Eclipse", 2007},
      {"Amanhecer", 2008},
      {"A Hospedeira", 2008},
      {"Sol da Meia-Noite", 2020}
    ]
  },
  %{
    slug: "mary-shelley",
    nome: "Mary Shelley",
    ocupacao: "Escritora",
    nascimento: ~D[1797-08-30],
    local: "Londres, Reino Unido",
    falecimento: ~D[1851-02-01],
    bio:
      "Escritora britânica, filha da filósofa Mary Wollstonecraft e do filósofo William Godwin. Publicou Frankenstein; ou, O Prometeu Moderno em 1818, aos 20 anos, obra frequentemente apontada como precursora da ficção científica.",
    obras: [{"Valperga", 1823}, {"O Último Homem", 1826}, {"Perkin Warbeck", 1830}]
  },
  %{
    slug: "ali-hazelwood",
    nome: "Ali Hazelwood",
    ocupacao: "Escritora e neurocientista",
    nascimento: nil,
    local: "Itália",
    falecimento: nil,
    bio:
      "Pseudônimo de uma autora italiana de romances contemporâneos, doutora em neurociência. Estreou na ficção com A Hipótese do Amor (2021), que acompanha uma doutoranda e um professor no meio acadêmico, e ficou conhecida pelas histórias com protagonistas mulheres na ciência.",
    obras: [{"Love on the Brain", 2022}, {"Love, Theoretically", 2023}, {"Check & Mate", 2023}]
  }
]

autor_por_nome =
  for dados <- autores, into: %{} do
    dados_autor = dados |> Map.delete(:obras) |> Map.put(:foto, Imagens.foto(dados.slug))
    autor = Repo.insert!(struct(Autor, dados_autor))

    for {titulo, ano} <- dados.obras do
      Repo.insert!(%Obra{autor_id: autor.id, titulo: titulo, ano: ano})
    end

    {autor.nome, autor}
  end

# ---------- Livros (livros.js + detalhesLivros.js) ----------
# {id do React, título, autor, ano, páginas, gêneros, sinopse}
# A capa vem de priv/static/images/capas/<título em slug>.jpg, se o arquivo existir
livros = [
  {1, "Diário de um Banana", "Jeff Kinney", 2007, 224, ["Infantojuvenil"],
   "Greg Heffley acaba de entrar no ensino fundamental e está decidido a ficar famoso. Enquanto tenta sobreviver ao primeiro ano, ele anota em seu diário as confusões com o melhor amigo Rowley, o irmão mais velho e os colegas, tudo contado com muito humor e ilustrações."},
  {2, "A Hora da Estrela", "Clarice Lispector", 1977, 88, ["Clássicos"],
   "Macabéa é uma jovem alagoana que vive no Rio de Janeiro, datilógrafa de vida modesta que pouco sabe sobre si mesma. Narrada por Rodrigo S.M., que se coloca na história e questiona o próprio ato de escrever, a novela acompanha o cotidiano e os sonhos simples da protagonista."},
  {3, "Memórias Póstumas de Brás Cubas", "Machado de Assis", 1881, 256, ["Clássicos"],
   "Já morto, Brás Cubas decide contar sua vida de além-túmulo, sem pressa nem pudor. Entre amores, ambições frustradas e reflexões irônicas, o defunto autor faz um retrato bem-humorado e cruel da sociedade carioca do século XIX."},
  {4, "The Stranger", "Albert Camus", 1942, 123, ["Clássicos"],
   "Em Argel, Meursault recebe a notícia da morte da mãe e reage com um distanciamento que chama a atenção de todos. Quando se envolve em um crime numa praia sob o sol forte, é o seu jeito de encarar a vida, mais do que o ato em si, que passa a ser julgado."},
  {5, "Crepúsculo", "Stephenie Meyer", 2005, 408, ["Romance", "Fantasia", "Infantojuvenil"],
   "Aos 17 anos, Bella Swan se muda para a pequena e chuvosa Forks, onde conhece o misterioso Edward Cullen. Quanto mais se aproxima dele e de sua família, mais ela descobre que há segredos perigosos por trás da beleza e da frieza de todos eles."},
  {6, "Frankenstein", "Mary Shelley", 1818, 280, ["Clássicos", "Ficção científica", "Terror"],
   "O cientista Victor Frankenstein, obcecado em desvendar o segredo da vida, dá vida a uma criatura feita de partes de cadáveres. Abandonada pelo criador, a criatura busca seu lugar no mundo, e a história vira uma reflexão sobre responsabilidade, solidão e os limites da ciência."},
  {7, "A Hipótese do Amor", "Ali Hazelwood", 2021, 384, ["Romance"],
   "Olive Smith, doutoranda, finge namorar o professor Adam Carlsen, famoso e temido, para convencer a amiga de que já está seguindo em frente. O acordo de conveniência, que mistura ciência, pressão acadêmica e muita tensão, começa a ganhar contornos que nenhum dos dois esperava."},
  {8, "O Alienista", "Machado de Assis", 1882, 96, ["Clássicos"],
   "Em Itaguaí, o doutor Simão Bacamarte decide fundar a Casa Verde, um hospício para tratar os casos de loucura da vila. À medida que seus critérios do que é são e insano mudam, a fronteira entre razão e loucura fica cada vez mais confusa."}
]

# mapa "id do React" -> livro, para montar estante e avaliações
livro_por_id =
  for {id, titulo, autor, ano, paginas, nomes_generos, sinopse} <- livros, into: %{} do
    livro =
      Repo.insert!(%Livro{
        titulo: titulo,
        autor_id: autor_por_nome[autor].id,
        ano: ano,
        paginas: paginas,
        sinopse: sinopse,
        capa: Imagens.capa(titulo)
      })

    # tabela de ligação livro <-> gênero
    Repo.insert_all(
      "livro_generos",
      Enum.map(nomes_generos, &%{livro_id: livro.id, genero_id: generos[&1].id})
    )

    {id, livro}
  end

# ---------- Usuários ----------
novo_usuario = fn nome, username, email, telefone ->
  Repo.insert!(%Usuario{
    nome: nome,
    username: username,
    email: email,
    telefone: telefone,
    hashed_password: senha,
    confirmed_at: agora
  })
end

# O usuário do React (UserContext.jsx)
marina = novo_usuario.("Marina Sena", "marinasena", "marina@email.com", "31999999999")

# "Lendo Agora" da Marina = lendoAgora do livros.js
for id <- [1, 2, 3, 4, 5] do
  Repo.insert!(%ItemEstante{usuario_id: marina.id, livro_id: livro_por_id[id].id, status: :lendo})
end

# ---------- Comunidade: quem escreveu as resenhas de detalhesLivros.js ----------
# {id do livro no React, nome, username, nota, resenha, data}
resenhas = [
  {1, "Ana Beatriz", "anabeatriz", 4.5,
   "Leitura leve e muito engraçada. Terminei em uma tarde e ri do começo ao fim.", "2026-08-14"},
  {1, "Lucas M.", "lucasm", 3.5,
   "Divertido, mas o Greg me irritou em vários momentos. Mesmo assim, vale pelas ilustrações.",
   "2026-07-02"},
  {2, "Carol Souza", "carolsouza", 5.0,
   "Curtinho e devastador. A Macabéa ficou comigo por dias depois que terminei.", "2026-09-03"},
  {2, "Rafael T.", "rafaelt", 4.0,
   "Não é uma leitura fácil no começo, mas a narração diferente compensa.", "2026-06-21"},
  {3, "Júlia Prado", "juliaprado", 5.0,
   "O humor do Brás Cubas envelheceu muito bem. Os capítulos curtos ajudam demais.",
   "2026-08-29"},
  {3, "Pedro H.", "pedroh", 3.5,
   "Gostei mais do final do que do começo, mas a ironia é impagável.", "2026-05-17"},
  {4, "Bia Nogueira", "bianogueira", 4.5,
   "Escrita seca e direta, que incomoda de um jeito bom. Fica na cabeça.", "2026-09-11"},
  {4, "Marcos V.", "marcosv", 4.0, "Curto, mas pede uma segunda leitura para absorver tudo.",
   "2026-07-25"},
  {5, "Larissa C.", "larissac", 3.0,
   "Nostalgia pura. A história tem altos e baixos, mas a atmosfera é ótima.", "2026-06-09"},
  {5, "Gustavo R.", "gustavor", 2.5,
   "Esperava mais do enredo, mas entendo por que marcou uma geração.", "2026-04-30"},
  {6, "Helena Duarte", "helenaduarte", 4.5,
   "Muito mais triste e filosófico do que eu imaginava. A criatura é o grande destaque.",
   "2026-08-05"},
  {6, "Tiago L.", "tiagol", 4.0,
   "Linguagem antiga, mas a história prende. Vale pelas discussões que levanta.", "2026-03-18"},
  {7, "Mariana F.", "marianaf", 5.0, "Fofo, divertido e viciante. Li em dois dias!",
   "2026-09-20"},
  {7, "Daniel S.", "daniels", 3.5, "Gostoso de ler, só achei alguns clichês previsíveis demais.",
   "2026-08-01"},
  {8, "Isabela M.", "isabelam", 4.5, "Uma crítica afiada em poucas páginas. Atual até hoje.",
   "2026-07-12"},
  {8, "Caio A.", "caioa", 4.0, "Ótima leitura rápida, com um final que faz pensar.", "2026-05-28"}
]

for {livro_id, nome, username, nota, resenha, data} <- resenhas do
  usuario = novo_usuario.(nome, username, "#{username}@exemplo.com", nil)
  quando = DateTime.new!(Date.from_iso8601!(data), ~T[12:00:00], "Etc/UTC")

  Repo.insert!(%Avaliacao{
    usuario_id: usuario.id,
    livro_id: livro_por_id[livro_id].id,
    nota: nota,
    resenha: resenha,
    inserted_at: quando,
    updated_at: quando
  })

  # quem avaliou já leu
  Repo.insert!(%ItemEstante{
    usuario_id: usuario.id,
    livro_id: livro_por_id[livro_id].id,
    status: :lido
  })
end

IO.puts("""
Seeds: #{Repo.aggregate(Usuario, :count)} usuários, #{Repo.aggregate(Autor, :count)} autores, \
#{Repo.aggregate(Livro, :count)} livros, #{Repo.aggregate(Avaliacao, :count)} avaliações.
Login: marina@email.com / wormboxd1234
""")

# Arquitetura

## Sumário

- [Visão geral](#visão-geral)
- [Supervisão](#supervisão)
- [Camada de dados](#camada-de-dados)
- [Camada web](#camada-web)
- [Banco de dados](#banco-de-dados)

## Visão geral

A aplicação roda num único processo do sistema operacional, iniciado com `mix phx.server` na porta 4000. O navegador recebe o HTML da primeira renderização e abre uma conexão WebSocket com o servidor. Cada aba aberta ganha um processo próprio do LiveView dentro da BEAM, a máquina virtual do Erlang. Esse processo guarda o estado da tela nos assigns e trata os eventos da interface. A cada mudança de estado, o template é renderizado de novo no servidor, e só os trechos alterados seguem para o navegador.

Não existe API REST nem frontend separado. O mesmo módulo, `TodoWeb.TodoLive`, guarda o estado, trata os eventos e descreve o HTML.

## Supervisão

```
lib/todo/application.ex
```

O `application.ex` define a árvore de supervisão. Os processos são iniciados na ordem da lista `children`: o Repo primeiro, depois a telemetria, o DNSCluster, o PubSub e, por último, o Endpoint, que atende as requisições. Se um deles cair, o supervisor reinicia só aquele processo. Um erro dentro de um LiveView também fica isolado no processo da aba: o navegador reconecta e um processo novo começa do `mount/3`.

## Camada de dados

```
lib/todo/
  repo.ex
  task.ex
  tasks.ex
priv/repo/migrations/
  <timestamp>_create_tasks_table.exs
```

O `repo.ex` declara o `Todo.Repo` com o adaptador do SQLite. A configuração do arquivo do banco fica em `config/config.exs`.

O `task.ex` define o schema `Todo.Task`, que espelha a tabela `tasks` numa struct `%Task{}`. A função `changeset/2` aceita apenas `title` e `completed` e exige o título, com a mensagem “Digite um título para a tarefa.” O mesmo changeset serve para criar e para atualizar, porque parte da struct recebida.

O `tasks.ex` é o contexto `Todo.Tasks`, a porta de entrada para os dados. Ele expõe `list_tasks/0`, `get_task/1`, `get_task!/1`, `change_task/2`, `create_task/1`, `update_task/2` e `delete_task/1`. O LiveView chama só essas funções e não conhece o Repo, então uma mudança na forma de consultar o banco fica restrita a esse arquivo.

A migration cria a tabela `tasks`. O Ecto registra as migrations aplicadas na tabela `schema_migrations` e usa o timestamp do nome do arquivo para saber a ordem.

## Camada web

```
lib/todo_web/
  router.ex
  live/todo_live.ex
  components/layouts.ex
  components/layouts/root.html.heex
  components/core_components.ex
assets/css/app.css
```

O `router.ex` liga a rota `/` ao `TodoLive` com `live`, o que mantém a página conectada pelo WebSocket.

O `todo_live.ex` tem o `mount/3`, que carrega as tarefas e prepara o formulário, uma cláusula de `handle_event/3` para cada evento da tela e o `render/1`, com o HTML em HEEx. O filtro escolhido e a tarefa à espera de confirmação também ficam nos assigns. O [fluxo de eventos](events.md) descreve cada evento.

O `layouts.ex` tem o `Layouts.app`, que envolve a tela com o fundo, a largura máxima e o `flash_group`, o componente que mostra as mensagens de `put_flash`. O `root.html.heex` é o esqueleto HTML, com a fonte e o tema claro fixo. O `core_components.ex` veio do gerador e fornece componentes como `<.form>` e a função `translate_error/1`.

O `app.css` configura o Tailwind CSS v4 dentro do próprio CSS, sem `tailwind.config.js`, e carrega o daisyUI. O tema `light` foi ajustado com as cores do projeto.

## Banco de dados

Os dados ficam no arquivo `todo.db`, na raiz do projeto. O `.gitignore` deixa de fora esse arquivo e os auxiliares `todo.db-shm` e `todo.db-wal`.

| Coluna | Tipo no schema | Uso |
| --- | --- | --- |
| `id` | `:id` | chave gerada pelo banco |
| `title` | `:string` | título da tarefa, obrigatório no changeset |
| `completed` | `:boolean` | `false` por padrão. O SQLite guarda 0 ou 1, e o Ecto devolve booleano |
| `inserted_at` | `:utc_datetime` | data de criação |
| `updated_at` | `:utc_datetime` | data da última alteração |

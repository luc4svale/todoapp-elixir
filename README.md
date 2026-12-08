# Todo List em Elixir e Phoenix LiveView

**[Assista ao vídeo de apresentação](https://drive.google.com/file/d/1A1_xlvqzsfHP30CIpYJvO2vm5xvqEzlh/view?usp=sharing)**

Gerenciador de tarefas desenvolvido na disciplina Introdução à Programação Funcional, do curso de Engenharia da Computação da UFMA. O projeto segue o [tutorial de Elixir e Phoenix LiveView](https://lambdageo-edu.github.io/lambdageo-tutorials/elixir/) do material didático da disciplina e acrescenta melhorias de organização e de interface.

## Sumário

- [Dupla](#dupla)
- [Funcionalidades](#funcionalidades)
- [Requisitos](#requisitos)
- [Como usar](#como-usar)
- [Estrutura principal](#estrutura-principal)
- [Decisões de processo](#decisões-de-processo)
- [Documentação](#documentação)
- [Uso de IA](#uso-de-ia)
- [Licença](#licença)

## Dupla

- Antonio Lucas da Silva Vale
- Izadora de Paula Santos Lima

## Funcionalidades

A aplicação permite criar tarefas, marcá-las como concluídas e filtrá-las entre pendentes e concluídas. Para excluir uma tarefa, é preciso confirmar a exclusão. Uma tarefa sem título é recusada pela validação do changeset, com a mensagem “Digite um título para a tarefa.” As tarefas são salvas em SQLite e persistem após o reinício do servidor.

A aplicação usa Elixir com Phoenix 1.8 e Phoenix LiveView 1.1. A interface é renderizada no servidor e atualizada por WebSocket, sem JavaScript escrito à mão. A persistência usa Ecto com SQLite, e o visual usa Tailwind CSS v4 com daisyUI.

## Requisitos

Erlang/OTP 26 ou superior, Elixir 1.17 ou superior e Git. O Node.js não é necessário, porque o Phoenix baixa os executáveis do Tailwind e do esbuild na primeira execução.

No Linux, o recarregamento automático do navegador depende do `inotify-tools`, instalado com `sudo apt install inotify-tools`.

## Como usar

```bash
git clone https://github.com/luc4svale/todoapp-elixir.git
cd todoapp-elixir
mix setup
```

O `mix setup` instala as dependências com `mix deps.get` e prepara o Tailwind e o esbuild.

Em seguida, crie o banco e aplique a migration.

```bash
mix ecto.create
mix ecto.migrate
```

O banco fica no arquivo `todo.db`, na raiz do projeto, fora do controle de versão.

Por fim, suba o servidor.

```bash
mix phx.server
```

A aplicação abre em http://localhost:4000.

## Estrutura principal

| Arquivo | Papel |
| --- | --- |
| `lib/todo_web/live/todo_live.ex` | o LiveView, com o estado, os eventos e o HTML da tela |
| `lib/todo/tasks.ex` | o contexto Tasks, que concentra o acesso ao banco |
| `lib/todo/task.ex` | o schema `Task` e o changeset com a validação |
| `lib/todo/repo.ex` | o Repo do Ecto, que representa a conexão com o banco |
| `priv/repo/migrations/` | a migration que cria a tabela `tasks` |
| `lib/todo_web/components/layouts.ex` | o layout da página e as mensagens de flash |
| `assets/css/app.css` | a configuração do Tailwind e o tema do daisyUI |

## Decisões de processo

Os sete commits pedidos no enunciado usam o texto exato dele. O sétimo reúne a exclusão e a conclusão de tarefas, que no tutorial são duas etapas. A aplicação se chama `todo`, com os módulos `Todo` e `TodoWeb`, parecidos com o projeto de Clojure, e só os nomes mudam em relação ao tutorial.

Depois do tutorial, com autorização do professor, vieram as melhorias do projeto de Clojure e a correção de três problemas encontrados ao seguir o tutorial. Os detalhes estão em [docs/decisions.md](docs/decisions.md).

## Documentação

- [Arquitetura](docs/architecture.md), com os módulos, a supervisão e o banco
- [Fluxo de eventos](docs/events.md), com os eventos do LiveView e o estado da tela
- [Decisões de processo](docs/decisions.md), com as diferenças em relação ao tutorial e as melhorias

## Uso de IA

O projeto foi desenvolvido com auxílio do Claude, assistente de IA da Anthropic, no modelo Opus 5.5, pelo claude.ai. A ferramenta foi usada para revisar o tutorial em busca de inconsistências antes do desenvolvimento, para propor a divisão das tarefas entre a dupla e as mensagens dos commits, para prototipar o redesenho da interface com daisyUI e para escrever a documentação, incluindo este README.

## Licença

MIT, conforme o arquivo [LICENSE](LICENSE).

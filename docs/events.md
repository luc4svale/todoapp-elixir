# Fluxo de eventos do LiveView

## Sumário

- [Ciclo de vida](#ciclo-de-vida)
- [Eventos](#eventos)
- [Estado da tela](#estado-da-tela)
- [O checkbox de conclusão](#o-checkbox-de-conclusão)

## Ciclo de vida

1. O navegador pede `GET /`. O `TodoLive` roda o `mount/3` e o `render/1`, e o servidor responde com o HTML completo.
2. O JavaScript do LiveView abre o WebSocket. O `mount/3` roda de novo, agora no processo que vai acompanhar a aba enquanto ela estiver aberta.
3. Cada interação vira um evento enviado pelo WebSocket. O `handle_event/3` correspondente recebe o nome do evento, os parâmetros e o socket, e devolve `{:noreply, socket}` com os assigns novos.
4. O LiveView renderiza o template com os assigns novos e envia ao navegador só as partes que mudaram.

O nome do evento escolhe a cláusula de `handle_event/3` por pattern matching. Um evento sem cláusula correspondente derruba o processo da aba com `FunctionClauseError`, e o navegador reconecta com um processo novo.

## Eventos

| Evento | Origem na tela | Binding | Parâmetros recebidos | Efeito |
| --- | --- | --- | --- | --- |
| `validate` | campo de nova tarefa, a cada tecla | `phx-change` | `%{"task" => %{"title" => "Estud"}}` | guarda no servidor o texto digitado, para que o formulário vazio depois de salvar limpe o campo |
| `save_task` | formulário de nova tarefa | `phx-submit` | `%{"task" => %{"title" => "Estudar Ecto"}}` | cria a tarefa e limpa o formulário. Com o título vazio, o formulário volta com o erro do changeset |
| `toggle_complete` | checkbox de cada tarefa | `phx-change` no formulário da tarefa, com `phx-value-id` | `%{"id" => "3", "task" => %{"completed" => "true"}}` | grava o novo valor de `completed` |
| `filter` | botões Todas, Pendentes e Concluídas | `phx-click` com `phx-value-status` | `%{"status" => "pending"}` | troca o filtro da lista |
| `ask_delete` | botão ✕ de cada tarefa | `phx-click` com `phx-value-id` | `%{"id" => "3"}` | abre o diálogo de confirmação |
| `cancel_delete` | botão Cancelar, fundo do diálogo e tecla Esc | `phx-click` e `phx-window-keydown` com `phx-key="Escape"` | `%{}` ou os dados da tecla | fecha o diálogo |
| `delete` | botão Excluir do diálogo | `phx-click` com `phx-value-id` | `%{"id" => "3"}` | exclui a tarefa, fecha o diálogo e mostra a mensagem de flash |

Os valores de `phx-value-*` chegam sempre como string. O Ecto converte o id para inteiro ao buscar a tarefa.

## Estado da tela

| Assign | Conteúdo |
| --- | --- |
| `tasks` | as tarefas lidas do banco pelo contexto Tasks |
| `form` | o formulário de nova tarefa, criado com `to_form/1` a partir de um changeset |
| `status_filter` | `"all"`, `"pending"` ou `"done"` |
| `confirm_delete` | a tarefa à espera de confirmação, ou `nil` com o diálogo fechado |
| `flash` | as mensagens de `put_flash/3`, exibidas pelo `Layouts.app` |

A lista visível não é guardada. O template a calcula a partir de `tasks` e `status_filter`, e o LiveView refaz o cálculo quando um dos dois muda.

## O checkbox de conclusão

Um checkbox desmarcado não é enviado num formulário HTML. Por isso, cada tarefa tem um campo oculto com o mesmo nome e valor `false`, antes do checkbox de valor `true`. Assim o servidor sempre recebe a chave `completed`, com `"true"` ou `"false"`. O `handle_event/3` compara o valor com `"true"` e não apenas a presença da chave, que existe nos dois casos.

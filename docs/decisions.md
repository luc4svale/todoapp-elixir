# Decisões de processo

## Sumário

- [Divisão do trabalho](#divisão-do-trabalho)
- [Diferenças em relação ao tutorial](#diferenças-em-relação-ao-tutorial)
- [Problemas encontrados no tutorial](#problemas-encontrados-no-tutorial)
- [Mensagens dos marcos](#mensagens-dos-marcos)
- [Melhorias depois do tutorial](#melhorias-depois-do-tutorial)

## Divisão do trabalho

No LiveView, a lógica da tela e o HTML ficam no mesmo arquivo, então não fazia sentido dividir o trabalho entre frontend e backend. A divisão foi por etapa do tutorial. A preparação do projeto, o banco de dados e a documentação ficaram com Antonio Lucas. A tela, com as ações de criar, concluir e excluir tarefas, ficou com Izadora. Cada parte foi feita em sequência, e o histórico de commits mostra essa ordem.

## Diferenças em relação ao tutorial

O repositório se chama `todoapp-elixir`, no mesmo padrão do `todoapp-clojure`. No tutorial, o nome da aplicação vem do nome da pasta, que lá é `elixir_todo_list`, e todos os módulos começam com `ElixirTodoList`. Aqui a aplicação foi gerada com o nome `todo`, e os módulos ficaram `Todo` e `TodoWeb`, parecidos com os do projeto de Clojure, que começam com `todo`. Só os nomes mudam: o código faz o mesmo que o do tutorial.

O projeto foi criado com a versão 1.8.1 do gerador do Phoenix, a mesma usada no tutorial. A versão mais recente do gerador cria o projeto com outra versão do LiveView, diferente da que o tutorial ensina.

## Problemas encontrados no tutorial

Seguindo o tutorial ao pé da letra, três problemas apareceram na tela. O código até o fim do tutorial foi mantido como ele ensina, e as correções entraram no commit que redesenha a interface.

- **O campo de nova tarefa não limpava.** Depois de adicionar uma tarefa, o texto continuava no campo, e um segundo clique criava a mesma tarefa de novo. O servidor só recebia o texto no momento do envio, então, para ele, o campo sempre esteve vazio. Ao "limpar" o campo, nada mudava do ponto de vista do servidor, e a tela não era atualizada. A correção foi enviar o texto ao servidor enquanto ele é digitado.
- **O botão de excluir ficava sobrando.** Ao excluir uma tarefa, o nome dela sumia, mas o botão de excluir continuava na tela até a página ser recarregada. Dois elementos da mesma tarefa tinham o mesmo identificador, e o LiveView, que usa esse identificador para saber o que atualizar, removia o elemento errado. A correção foi dar um identificador diferente a um deles.
- **O fim da página ficava escuro.** Com o computador no modo escuro, a parte de baixo da página continuava escura, mesmo com o tema claro ativado. O tutorial aplica o tema claro só ao corpo da página, e não à página inteira. A correção foi aplicar o tema à página inteira.

## Mensagens dos marcos

Os sete commits pedidos no enunciado usam o texto exato dele. O sétimo cobre a exclusão e a conclusão de tarefas, que no tutorial são duas etapas separadas, por isso as duas entraram num commit só. Os demais commits seguem o mesmo padrão de mensagem, o Conventional Commits.

## Melhorias depois do tutorial

Com autorização do professor, foram feitas as mesmas melhorias do projeto de Clojure.

- O acesso ao banco de dados foi reunido num único módulo, `Todo.Tasks`, e a tela passou a usar só esse módulo.
- A mensagem de erro do título passou a ser em português: “Digite um título para a tarefa.”
- A interface foi redesenhada com o visual do projeto de Clojure. Os avisos de sucesso passaram para a parte de baixo da tela, onde não cobrem o conteúdo.
- A lista ganhou filtros entre todas, pendentes e concluídas.
- Excluir uma tarefa passou a pedir confirmação.

Duas correções feitas no projeto de Clojure não foram necessárias aqui, porque as ferramentas do Phoenix já evitam os problemas que elas resolviam.

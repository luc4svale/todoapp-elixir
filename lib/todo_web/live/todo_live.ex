defmodule TodoWeb.TodoLive do
  use TodoWeb, :live_view

  alias Todo.Tasks

  @status_filters [{"all", "Todas"}, {"pending", "Pendentes"}, {"done", "Concluídas"}]

  @impl true
  def mount(_params, _session, socket) do
    tasks = Tasks.list_tasks()
    changeset = Tasks.change_task()
    form = to_form(changeset)

    socket =
      assign(socket,
        tasks: tasks,
        form: form,
        status_filter: "all",
        confirm_delete: nil
      )

    {:ok, socket}
  end

  @impl true
  def handle_event("validate", %{"task" => task_params}, socket) do
    changeset = Tasks.change_task(%Todo.Task{}, task_params)
    {:noreply, assign(socket, form: to_form(changeset))}
  end

  @impl true
  def handle_event("save_task", %{"task" => task_params}, socket) do
    socket_atualizado =
      case Tasks.create_task(task_params) do
        {:ok, _new_task} ->
          novo_changeset_vazio = Tasks.change_task()

          socket
          |> assign(:tasks, Tasks.list_tasks())
          |> assign(:form, to_form(novo_changeset_vazio))
          |> put_flash(:info, "Tarefa salva com sucesso!")

        {:error, failed_changeset} ->
          assign(socket, form: to_form(failed_changeset))
      end

    {:noreply, socket_atualizado}
  end

  @impl true
  def handle_event("filter", %{"status" => status}, socket) do
    socket =
      socket
      |> assign(:status_filter, status)
      |> clear_form_errors()

    {:noreply, socket}
  end

  @impl true
  def handle_event("ask_delete", %{"id" => id}, socket) do
    {:noreply, assign(socket, :confirm_delete, Tasks.get_task(id))}
  end

  @impl true
  def handle_event("cancel_delete", _params, socket) do
    {:noreply, assign(socket, :confirm_delete, nil)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    task = Tasks.get_task(id)

    if task do
      Tasks.delete_task(task)
    end

    socket =
      socket
      |> assign(:tasks, Tasks.list_tasks())
      |> assign(:confirm_delete, nil)
      |> put_flash(:info, "Tarefa removida com sucesso!")
      |> clear_form_errors()

    {:noreply, socket}
  end

  @impl true
  def handle_event("toggle_complete", %{"id" => id, "task" => task_params}, socket) do
    task = Tasks.get_task!(id)
    completed_status = task_params["completed"] == "true"
    Tasks.update_task(task, %{completed: completed_status})

    socket =
      socket
      |> assign(tasks: Tasks.list_tasks())
      |> clear_form_errors()

    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="grid gap-6 rounded-[22px] border border-white/90 bg-base-100/85 p-6 shadow-[0_2px_6px_rgba(20,60,80,0.06),0_24px_60px_rgba(20,60,80,0.14)] backdrop-blur-md sm:rounded-[28px] sm:p-10">
        <h1 class="text-[28px] font-extrabold tracking-tight sm:text-[34px]">Todo App</h1>

        <div class="grid gap-2">
          <.form
            for={@form}
            id="task-form"
            phx-change="validate"
            phx-submit="save_task"
            class="flex flex-wrap gap-2.5 rounded-[18px] border border-base-300 bg-base-100 p-2 shadow-[0_6px_18px_rgba(20,60,80,0.06)] sm:flex-nowrap"
          >
            <input
              type="text"
              id={@form[:title].id}
              name={@form[:title].name}
              value={@form[:title].value}
              placeholder="O que precisa ser feito?"
              autocomplete="off"
              aria-label="Nova tarefa"
              class="input input-ghost h-12 min-w-0 flex-1 basis-full rounded-xl border-0 text-[17px] focus:bg-[#f4f8f9] focus:outline-none sm:basis-auto"
            />
            <button
              type="submit"
              phx-disable-with="Salvando..."
              class="btn btn-primary h-12 flex-1 rounded-xl border-0 bg-linear-135 from-[#1bb3a5] to-primary px-6 text-[17px] font-bold shadow-[0_8px_18px_rgba(18,153,142,0.3)] hover:-translate-y-px sm:flex-none"
            >
              Adicionar
            </button>
          </.form>
          <p :for={msg <- Enum.map(@form[:title].errors, &translate_error/1)} class="px-2 text-sm text-error">
            {msg}
          </p>
        </div>

        <div role="group" aria-label="Filtrar por status" class="grid grid-cols-3 gap-1 rounded-[14px] bg-[#f4f8f9] p-1">
          <button
            :for={{status, label} <- status_filters()}
            type="button"
            phx-click="filter"
            phx-value-status={status}
            aria-pressed={to_string(@status_filter == status)}
            class={[
              "btn btn-ghost h-auto rounded-[10px] border-0 px-3 py-2 text-[15px] font-semibold",
              if(@status_filter == status,
                do: "bg-base-100 text-[#0d7c73] shadow-[0_1px_4px_rgba(20,60,80,0.1)] hover:bg-base-100",
                else: "text-base-content/60 hover:bg-transparent hover:text-base-content"
              )
            ]}
          >
            {label}
          </button>
        </div>

        <p
          :if={visible_tasks(@tasks, @status_filter) == []}
          class="rounded-[18px] border-2 border-dashed border-base-300 px-4 py-10 text-center text-base-content/60"
        >
          {empty_message(@tasks)}
        </p>

        <ul :if={visible_tasks(@tasks, @status_filter) != []} id="task-list" class="grid gap-2.5">
          <li
            :for={task <- visible_tasks(@tasks, @status_filter)}
            id={"task-#{task.id}"}
            class={[
              "flex items-center gap-3.5 rounded-[14px] px-4 py-3.5 transition hover:translate-x-0.5",
              if(task.completed, do: "bg-[#e3f4f1]", else: "bg-[#f4f8f9] hover:bg-[#eaf3f4]")
            ]}
          >
            <% task_form = Tasks.change_task(task) |> to_form(id: "toggle-#{task.id}") %>

            <.form for={task_form} phx-change="toggle_complete" phx-value-id={task.id} class="flex">
              <input type="hidden" name={task_form[:completed].name} value="false" />
              <input
                type="checkbox"
                id={task_form[:completed].id}
                name={task_form[:completed].name}
                value="true"
                checked={task.completed}
                aria-label={"Concluir “#{task.title}”"}
                class="checkbox checkbox-primary size-[22px] rounded-md"
              />
            </.form>

            <span class={[
              "flex-1 font-medium [overflow-wrap:anywhere]",
              task.completed && "text-base-content/60 line-through decoration-primary/60"
            ]}>
              {task.title}
            </span>

            <button
              type="button"
              phx-click="ask_delete"
              phx-value-id={task.id}
              aria-label={"Excluir “#{task.title}”"}
              class="btn btn-ghost btn-square size-9 rounded-[10px] border-0 text-base text-base-content/60 hover:bg-error/10 hover:text-error"
            >
              ✕
            </button>
          </li>
        </ul>
      </div>

      <div
        :if={@confirm_delete}
        id="confirm-delete"
        class="modal modal-open"
        phx-window-keydown="cancel_delete"
        phx-key="Escape"
      >
        <div
          role="alertdialog"
          aria-modal="true"
          aria-labelledby="confirm-delete-title"
          class="modal-box grid max-w-[420px] gap-2.5 rounded-[22px] p-7"
        >
          <h2 id="confirm-delete-title" class="text-[21px] font-extrabold">Excluir tarefa?</h2>
          <p class="text-base-content/60">
            “{@confirm_delete.title}” será removida. Essa ação não pode ser desfeita.
          </p>
          <div class="modal-action mt-2">
            <button type="button" class="btn" phx-click="cancel_delete" phx-mounted={JS.focus()}>
              Cancelar
            </button>
            <button
              type="button"
              class="btn btn-error"
              phx-click="delete"
              phx-value-id={@confirm_delete.id}
            >
              Excluir
            </button>
          </div>
        </div>
        <div class="modal-backdrop bg-[#142d3c]/35 backdrop-blur-sm" phx-click="cancel_delete"></div>
      </div>
    </Layouts.app>
    """
  end

  defp clear_form_errors(socket) do
    changeset = Tasks.change_task(%Todo.Task{}, socket.assigns.form.params)
    assign(socket, form: to_form(changeset))
  end

  defp status_filters, do: @status_filters

  defp visible_tasks(tasks, "pending"), do: Enum.reject(tasks, & &1.completed)
  defp visible_tasks(tasks, "done"), do: Enum.filter(tasks, & &1.completed)
  defp visible_tasks(tasks, _status), do: tasks

  defp empty_message([]), do: "Nenhuma tarefa ainda. Comece adicionando uma acima."
  defp empty_message(_tasks), do: "Nenhuma tarefa neste filtro."
end

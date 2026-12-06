defmodule Todo.Tasks do
  alias Todo.Repo
  alias Todo.Task

  def list_tasks do
    Repo.all(Task)
  end

  def get_task(id), do: Repo.get(Task, id)

  def get_task!(id), do: Repo.get!(Task, id)

  def change_task(task \\ %Task{}, attrs \\ %{}) do
    Task.changeset(task, attrs)
  end

  def create_task(attrs) do
    %Task{}
    |> Task.changeset(attrs)
    |> Repo.insert()
  end

  def update_task(%Task{} = task, attrs) do
    task
    |> Task.changeset(attrs)
    |> Repo.update()
  end

  def delete_task(%Task{} = task) do
    Repo.delete(task)
  end
end

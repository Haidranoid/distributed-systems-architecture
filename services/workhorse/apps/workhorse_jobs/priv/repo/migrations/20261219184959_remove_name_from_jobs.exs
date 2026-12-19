defmodule WorkhorseJobs.Repo.Migrations.RemoveNameFromJobs do
  use Ecto.Migration

  def change do
    alter table(:jobs) do
      remove :name
    end
  end
end

defmodule WorkhorseJobs.Repo.Migrations.RemoveEventIdFromJobs do
  use Ecto.Migration

  def change do
    alter table(:jobs) do
      remove :event_id
    end
  end
end

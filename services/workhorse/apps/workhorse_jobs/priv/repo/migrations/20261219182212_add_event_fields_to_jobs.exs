defmodule WorkhorseJobs.Repo.Migrations.AddEventFieldsToJobs do
  use Ecto.Migration

  def change do
    alter table(:jobs) do
      add :event_id, :uuid
      add :task, :string
      add :payload, :map
    end

    create unique_index(:jobs, [:event_id])
  end
end

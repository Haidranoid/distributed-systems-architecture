defmodule WorkhorseServiceJobs.Jobs.Job do
  use Ecto.Schema
  import Ecto.Changeset

  @type status :: :created | :canceled | :scheduled | :running | :stopped | :successful | :failed

  @type t :: %__MODULE__{
          id: integer() | nil,
          name: String.t() | nil,
          status: status() | nil,
          scheduled_at: DateTime.t() | nil,
          started_at: DateTime.t() | nil,
          completed_at: DateTime.t() | nil,
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  schema "jobs" do
    field(:status, Ecto.Enum,
      values: [:created, :canceled, :scheduled, :running, :stopped, :successful, :failed],
      default: :created
    )

    field(:name, :string)
    field(:scheduled_at, :utc_datetime)
    field(:started_at, :utc_datetime)
    field(:completed_at, :utc_datetime)

    timestamps()
  end

  @doc false
  def changeset(job, attrs) do
    job
    |> cast(attrs, [:name, :status, :scheduled_at, :started_at, :completed_at])
    |> validate_required([:name, :status, :scheduled_at, :started_at, :completed_at])
  end

  # CREATE 
  def create_changeset(job, attrs) do
    job
    |> cast(attrs, [:name])
    |> validate_required([:name])
  end

  # UPDATE 
  def update_changeset(job, attrs) do
    job
    |> cast(attrs, [:name, :status])
    |> validate_required([:name, :status])
  end
end

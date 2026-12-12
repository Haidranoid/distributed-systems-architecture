defmodule WorkhorseServiceJobs.Jobs.Job do
  use Ecto.Schema
  import Ecto.Changeset
  import WorkhorseServiceJobs.Jobs.Utils
  alias WorkhorseServiceDomain.Jobs

  @type t :: %__MODULE__{
          id: integer() | nil,
          name: String.t() | nil,
          status: Jobs.Statuses.t() | nil,
          scheduled_at: DateTime.t() | nil,
          started_at: DateTime.t() | nil,
          completed_at: DateTime.t() | nil,
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  schema "jobs" do
    field(:status, Ecto.Enum,
      values: [:created, :scheduled, :queued, :running, :successful, :failed, :canceled, :stopped],
      default: :created
    )

    field(:name, :string)
    field(:scheduled_at, :utc_datetime)
    field(:started_at, :utc_datetime)
    field(:completed_at, :utc_datetime)

    timestamps()
  end

  @doc false
  @spec create_changeset(t(), map()) :: Ecto.Changeset.t()
  def create_changeset(job, attrs) do
    job
    |> cast(attrs, [:name])
    |> validate_required([:name])
  end

  @doc false
  @spec schedule_changeset(t(), map()) :: Ecto.Changeset.t()
  def schedule_changeset(job, attrs) do
    job
    |> cast(attrs, [:scheduled_at])
    |> put_change(:status, :scheduled)
    |> validate_required([:scheduled_at])
    |> validate_future_date(:scheduled_at)
  end

  @doc false
  @spec start_changeset(t()) :: Ecto.Changeset.t()
  def start_changeset(job) do
    job
    |> change(
      status: :running,
      started_at: DateTime.utc_now() |> DateTime.truncate(:second)
    )
  end

  @doc false
  @spec cancel_changeset(t()) :: Ecto.Changeset.t()
  def cancel_changeset(job) do
    job
    |> change(status: :canceled)
  end

  #########################################################
  ## Generated
  #########################################################
  @doc false
  def changeset(job, attrs) do
    job
    |> cast(attrs, [:name, :status, :scheduled_at, :started_at, :completed_at])
    |> validate_required([:name, :status, :scheduled_at, :started_at, :completed_at])
  end

  @spec update_changeset(t(), map()) :: Ecto.Changeset.t()
  def update_changeset(job, attrs) do
    job
    |> cast(attrs, Jobs.all_statuses())
    |> validate_required(Jobs.all_statuses())
  end
end

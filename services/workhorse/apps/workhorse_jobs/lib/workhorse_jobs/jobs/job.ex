defmodule WorkhorseJobs.Jobs.Job do
  use Ecto.Schema
  import Ecto.Changeset
  import WorkhorseJobs.Jobs.ChangesetValidations
  alias WorkhorseDomain.Jobs.Statuses

  @type t :: %__MODULE__{
          id: integer() | nil,
          status: Statuses.t() | nil,
          event_id: Ecto.UUID.t() | nil,
          task: String.t() | nil,
          payload: map() | nil,
          scheduled_at: DateTime.t() | nil,
          started_at: DateTime.t() | nil,
          completed_at: DateTime.t() | nil,
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  schema "jobs" do
    field(:status, Ecto.Enum,
      values: Statuses.all(),
      default: :created
    )

    field(:event_id, Ecto.UUID)
    field(:task, :string)
    field(:payload, :map)
    field(:scheduled_at, :utc_datetime)
    field(:started_at, :utc_datetime)
    field(:completed_at, :utc_datetime)

    timestamps()
  end

  @spec create_changeset(t(), map()) :: Ecto.Changeset.t()
  def create_changeset(job, attrs) do
    job
    |> cast(attrs, [:event_id, :task, :payload])
    |> validate_required([:event_id, :task, :payload])
    |> unique_constraint(:event_id)
  end

  @spec schedule_changeset(t(), map()) :: Ecto.Changeset.t()
  def schedule_changeset(job, attrs) do
    job
    |> cast(attrs, [:scheduled_at])
    |> put_change(:status, :scheduled)
    |> validate_required([:scheduled_at])
    |> validate_future_date(:scheduled_at)
  end

  @spec queue_changeset(t()) :: Ecto.Changeset.t()
  def queue_changeset(job) do
    job
    |> change(status: :queued)
  end

  @spec start_changeset(t()) :: Ecto.Changeset.t()
  def start_changeset(job) do
    job
    |> change(
      status: :started,
      started_at: DateTime.utc_now() |> DateTime.truncate(:second)
    )
  end

  @spec complete_changeset(t()) :: Ecto.Changeset.t()
  def complete_changeset(job) do
    job
    |> change(
      status: :completed,
      completed_at: DateTime.utc_now() |> DateTime.truncate(:second)
    )
  end

  @spec fail_changeset(t()) :: Ecto.Changeset.t()
  def fail_changeset(job) do
    job
    |> change(
      status: :failed,
      completed_at: DateTime.utc_now() |> DateTime.truncate(:second)
    )
  end

  @spec stop_changeset(t()) :: Ecto.Changeset.t()
  def stop_changeset(job) do
    job
    |> change(
      status: :stopped,
      completed_at: DateTime.utc_now() |> DateTime.truncate(:second)
    )
  end

  @spec cancel_changeset(t()) :: Ecto.Changeset.t()
  def cancel_changeset(job) do
    job
    |> change(
      status: :canceled,
      completed_at: DateTime.utc_now() |> DateTime.truncate(:second)
    )
  end
end

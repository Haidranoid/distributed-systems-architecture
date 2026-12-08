defmodule WorkhorseServiceJobs.Jobs do
  @moduledoc """
  The Jobs context.
  """

  import Ecto.Query, warn: false
  alias WorkhorseServiceJobs.Repo

  alias WorkhorseServiceJobs.Jobs.Job

  @doc """
  Returns the list of jobs.

  ## Examples

      iex> list_jobs()
      [%Job{}, ...]

  """
  def list_jobs do
    Repo.all(Job)
  end

  @doc """
  Gets a single job.

  Raises `Ecto.NoResultsError` if the Job does not exist.

  ## Examples

      iex> get_job!(123)
      %Job{}

      iex> get_job!(456)
      ** (Ecto.NoResultsError)

  """
  def get_job!(id), do: Repo.get!(Job, id)

  @doc """
  Creates a job.

  ## Examples

      iex> create_job(%{field: value})
      {:ok, %Job{}}

      iex> create_job(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_job(attrs) do
    %Job{}
    |> Job.create_changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Schedules a job.

  """
  def schedule_job(%Job{status: :created} = job, attrs) do
    job
    |> Job.schedule_changeset(attrs)
    |> Repo.update()
  end

  def schedule_job(%Job{}, _attrs) do
    {:error, :invalid_transition}
  end

  @doc """
  Cancels a job.

  """
  def cancel_job(%Job{status: status} = job) when status in [:created, :scheduled, :queued] do
    job
    |> Job.cancel_changeset()
    |> Repo.update()
  end

  def cancel_job(%Job{}) do
    {:error, :invalid_transition}
  end

  @doc """
  Updates a job.

  ## Examples

      iex> update_job(job, %{field: new_value})
      {:ok, %Job{}}

      iex> update_job(job, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_job(%Job{} = job, attrs) do
    job
    |> Job.update_changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a job.

  ## Examples

      iex> delete_job(job)
      {:ok, %Job{}}

      iex> delete_job(job)
      {:error, %Ecto.Changeset{}}

  """
  def delete_job(%Job{} = job) do
    Repo.delete(job)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking job changes.

  ## Examples

      iex> change_job(job)
      %Ecto.Changeset{data: %Job{}}

  """
  def change_job(%Job{} = job, attrs \\ %{}) do
    Job.changeset(job, attrs)
  end

  # @doc """
  # Returns the list of valid job statuses.

  # ## Examples

  #    iex> list_status()
  #    [:created, :scheduled, :queued, :running, :successful, :failed, :canceled, :stopped]

  # """
  # @spec list_status() :: [Job.status()]
  # def list_status, do: Ecto.Enum.values(Job, :status)

  @doc """
  Casts a status string or a list of status strings into valid job status atoms.

  Any invalid or unrecognized values are ignored and filtered out.

  ## Examples

      iex> cast_status("running")
      [:running]

      iex> cast_status(["created", "invalid", "success"])
      [:created, :success]
      
      iex> cast_status(nil)
      []

  """
  @spec cast_status(String.t() | [String.t()] | term()) :: [Job.status()]
  def cast_status(status) when is_binary(status), do: validate_status(status)

  def cast_status(list_status) when is_list(list_status),
    do: Enum.flat_map(list_status, &cast_status/1)

  def cast_status(_), do: []

  defp validate_status(status) when is_binary(status) do
    case Ecto.Enum.cast_value(Job, :status, status) do
      {:ok, valid_atom} -> [valid_atom]
      :error -> []
    end
  end
end

defmodule WorkhorseJobs.Jobs do
  @moduledoc false

  import Ecto.Query, warn: false

  alias WorkhorseJobs.Jobs.Job
  alias WorkhorseJobs.Jobs.JobStatus
  alias WorkhorseJobs.Jobs.JobTransition
  alias WorkhorseJobs.Repo

  # @dialyzer {:no_opaque, [create_scheduled_job: 2]}

  @doc """
  Returns the list of jobs.

  ## Examples

      iex> list_jobs()
      [%Job{}, ...]

  """
  @spec list_jobs() :: [Job.t()]
  def list_jobs do
    Repo.all(Job)
  end

  @spec list_due_jobs(DateTime.t()) :: [Job.t()]
  def list_due_jobs(%DateTime{} = now) do
    query =
      from(job in Job,
        where: job.status == :scheduled,
        where: job.scheduled_at <= ^now,
        order_by: [asc: job.scheduled_at]
      )

    Repo.all(query)
  end

  @spec list_started_jobs() :: [Job.t()]
  def list_started_jobs do
    from(job in Job, where: job.status == :started)
    |> Repo.all()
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
  @spec get_job!(term()) :: Job.t()
  def get_job!(id), do: Repo.get!(Job, id)

  @spec claim_next_job() :: {:ok, Job.t() | nil} | {:error, term()}
  def claim_next_job do
    query =
      from(job in Job,
        where: job.status == ^JobStatus.queued(),
        order_by: job.scheduled_at,
        limit: 1,
        lock: "FOR UPDATE SKIP LOCKED"
      )

    Repo.transaction(fn ->
      with %Job{} = job <- Repo.one(query),
           {:ok, started_job} <- start_job(job) do
        started_job
      else
        nil -> nil
        {:error, reason} -> Repo.rollback(reason)
      end
    end)
  end

  @spec create_job(map()) :: {:ok, Job.t()} | {:error, Ecto.Changeset.t()}
  def create_job(attrs) do
    %Job{}
    |> Job.create_changeset(attrs)
    |> Repo.insert()
  end

  @spec update_to_queued_job(Job.t()) ::
          {:ok, Job.t()} | {:error, Ecto.Changeset.t() | :invalid_transition}
  def update_to_queued_job(%Job{} = job) do
    if JobTransition.valid?(job.status, :queued) do
      job
      |> Job.queue_changeset()
      |> Repo.update()
    else
      {:error, :invalid_transition}
    end
  end

  @spec update_to_started_job(Job.t()) ::
          {:ok, Job.t()} | {:error, Ecto.Changeset.t() | :invalid_transition}
  def update_to_started_job(%Job{} = job) do
    if JobTransition.valid?(job.status, :started) do
      job
      |> Job.start_changeset()
      |> Repo.update()
    else
      {:error, :invalid_transition}
    end
  end

  @spec update_to_completed_job(Job.t()) ::
          {:ok, Job.t()} | {:error, Ecto.Changeset.t() | :invalid_transition}
  def update_to_completed_job(%Job{} = job) do
    if JobTransition.valid?(job.status, :completed) do
      job
      |> Job.complete_changeset()
      |> Repo.update()
    else
      {:error, :invalid_transition}
    end
  end

  @spec update_to_failed_job(Job.t()) ::
          {:ok, Job.t()} | {:error, Ecto.Changeset.t() | :invalid_transition}
  def update_to_failed_job(%Job{} = job) do
    if JobTransition.valid?(job.status, :failed) do
      job
      |> Job.fail_changeset()
      |> Repo.update()
    else
      {:error, :invalid_transition}
    end
  end

  @spec update_to_stopped_job(Job.t()) ::
          {:ok, Job.t()} | {:error, Ecto.Changeset.t() | :invalid_transition}
  def update_to_stopped_job(%Job{} = job) do
    if JobTransition.valid?(job.status, :stopped) do
      job
      |> Job.stop_changeset()
      |> Repo.update()
    else
      {:error, :invalid_transition}
    end
  end

  @spec update_to_canceled_job(Job.t()) ::
          {:ok, Job.t()} | {:error, Ecto.Changeset.t() | :invalid_transition}
  def update_to_canceled_job(%Job{} = job) do
    if JobTransition.valid?(job.status, :canceled) do
      job
      |> Job.cancel_changeset()
      |> Repo.update()
    else
      {:error, :invalid_transition}
    end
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

  # @doc """
  # Creates and schedules a job atomically.
  # """
  # @spec create_scheduled_job(map(), map()) ::
  #         {:ok, Job.t()} | {:error, Ecto.Changeset.t()}
  # def create_scheduled_job(attrs, schedule_attrs) do
  #   Multi.new()
  #   |> Multi.insert(:job, Job.create_changeset(%Job{}, attrs))
  #   |> Multi.update(:scheduled_job, fn %{job: job} ->
  #     Job.schedule_changeset(job, schedule_attrs)
  #   end)
  #   |> Repo.transact()
  #   |> case do
  #     {:ok, %{scheduled_job: job}} -> {:ok, job}
  #     {:error, _operation, changeset, _changes} -> {:error, changeset}
  #   end
  # end

  # @doc """
  # Returns an `%Ecto.Changeset{}` for tracking job changes.

  ### Examples

  #    iex> change_job(job)
  #    %Ecto.Changeset{data: %Job{}}

  # """
  # def change_job(%Job{} = job, attrs \\ %{}) do
  #  Job.changeset(job, attrs)
  # end

  # @doc """
  # Updates a job.
  #
  # ## Examples
  #
  #     iex> update_job(job, %{field: new_value})
  #     {:ok, %Job{}}
  #
  #     iex> update_job(job, %{field: bad_value})
  #     {:error, %Ecto.Changeset{}}
  #
  # """
  # def update_job(%Job{} = job, attrs) do
  #   job
  #   |> Job.update_changeset(attrs)
  #   |> Repo.update()
  # end
  #
  #
end

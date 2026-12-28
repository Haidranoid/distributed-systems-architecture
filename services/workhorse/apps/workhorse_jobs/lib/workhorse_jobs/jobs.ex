defmodule WorkhorseJobs.Jobs do
  @moduledoc """
  The Jobs context.
  """

  import Ecto.Query, warn: false

  alias WorkhorseJobs.Jobs.Job
  alias WorkhorseJobs.Jobs.Statuses
  alias WorkhorseJobs.Jobs.Transitions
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

  @doc """
  Returns the list of jobs due.
  """
  @spec list_jobs_due(DateTime.t()) :: [Job.t()]
  def list_jobs_due(%DateTime{} = now) do
    query =
      from(job in Job,
        where: job.status == :scheduled,
        where: job.scheduled_at <= ^now,
        order_by: [asc: job.scheduled_at]
      )

    Repo.all(query)
  end

  @doc """
  Returns the list of jobs started.
  """
  @spec list_jobs_started() :: [Job.t()]
  def list_jobs_started do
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
        where: job.status == ^Statuses.queued(),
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

  @doc """
  Creates a job.
  """
  @spec create_job(map()) :: {:ok, Job.t()} | {:error, Ecto.Changeset.t()}
  def create_job(attrs) do
    %Job{}
    |> Job.create_changeset(attrs)
    |> Repo.insert()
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

  @doc """
  Queues a job.
  """
  @spec queue_job(Job.t()) :: {:ok, Job.t()} | {:error, Ecto.Changeset.t() | :invalid_transition}
  def queue_job(%Job{} = job) do
    if can_transition?(job.status, :queued) do
      job
      |> Job.queue_changeset()
      |> Repo.update()
    else
      {:error, :invalid_transition}
    end
  end

  @doc """
  Starts a job.
  """
  @spec start_job(Job.t()) :: {:ok, Job.t()} | {:error, Ecto.Changeset.t() | :invalid_transition}
  def start_job(%Job{} = job) do
    if can_transition?(job.status, :started) do
      job
      |> Job.start_changeset()
      |> Repo.update()
    else
      {:error, :invalid_transition}
    end
  end

  @doc """
  Completes a job.
  """
  @spec complete_job(Job.t()) ::
          {:ok, Job.t()} | {:error, Ecto.Changeset.t() | :invalid_transition}
  def complete_job(%Job{} = job) do
    if can_transition?(job.status, :completed) do
      job
      |> Job.complete_changeset()
      |> Repo.update()
    else
      {:error, :invalid_transition}
    end
  end

  @doc """
  Fails a job.
  """
  @spec fail_job(Job.t()) ::
          {:ok, Job.t()} | {:error, Ecto.Changeset.t() | :invalid_transition}
  def fail_job(%Job{} = job) do
    if can_transition?(job.status, :failed) do
      job
      |> Job.fail_changeset()
      |> Repo.update()
    else
      {:error, :invalid_transition}
    end
  end

  @doc """
  Stops a job.
  """
  @spec stop_job(Job.t()) :: {:ok, Job.t()} | {:error, Ecto.Changeset.t() | :invalid_transition}
  def stop_job(%Job{} = job) do
    if can_transition?(job.status, :stopped) do
      job
      |> Job.stop_changeset()
      |> Repo.update()
    else
      {:error, :invalid_transition}
    end
  end

  @doc """
  Cancels a job.
  """
  @spec cancel_job(Job.t()) :: {:ok, Job.t()} | {:error, Ecto.Changeset.t() | :invalid_transition}
  def cancel_job(%Job{} = job) do
    if can_transition?(job.status, :canceled) do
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

  #########################################################
  ### Statuses
  #########################################################

  @doc """
  Validates if a `Job` status exists. 
  """
  @spec valid_status?(term()) :: boolean()
  def valid_status?(status), do: status in Statuses.all()

  @doc """
  Returns a map of valid job statuses for dot-access.

  ## Examples

      iex> Jobs.statuses().completed
      :completed

      iex> Jobs.statuses().failed
      :failed

  """
  @spec statuses() :: %{required(Statuses.t()) => Statuses.t()}
  def statuses, do: Map.new(Statuses.all(), &{&1, &1})

  @doc """
  Casts a status string or a list of status strings into valid job status atoms.

  Any invalid or unrecognized values are ignored and filtered out.

  ## Examples

      iex> cast_status("started")
      [:started]

      iex> cast_status(["created", "invalid", "success"])
      [:created, :success]
      
      iex> cast_status(nil)
      []

  """
  @spec cast_status(String.t()) :: [Statuses.t()]
  def cast_status(status) when is_binary(status), do: to_status(status)

  @spec cast_status([String.t()]) :: [Statuses.t()]
  def cast_status(statuses) when is_list(statuses),
    do: Enum.flat_map(statuses, &cast_status/1)

  @spec cast_status(term()) :: [Statuses.t()]
  def cast_status(_), do: []

  @spec to_status(String.t()) :: [Statuses.t()]
  def to_status(status) when is_binary(status) do
    case Enum.find(Statuses.all(), &(Atom.to_string(&1) == status)) do
      nil -> []
      valid_status -> [valid_status]
    end
  end

  #########################################################
  ### Transitions
  #########################################################
  @spec transitions_from(term()) :: [Statuses.t()]
  def transitions_from(status), do: Map.get(Transitions.all(), status, [])

  @spec can_transition?(term(), term()) :: boolean()
  def can_transition?(current, target) do
    valid_status?(current) and Enum.member?(transitions_from(current), target)
  end
end

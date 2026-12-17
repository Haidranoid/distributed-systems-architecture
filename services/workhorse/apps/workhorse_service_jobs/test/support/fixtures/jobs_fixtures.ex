defmodule WorkhorseServiceJobs.JobsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `WorkhorseServiceJobs.Jobs` context.
  """

  alias WorkhorseServiceJobs.Jobs

  def utc_datetime?(value) do
    match?(%DateTime{time_zone: "Etc/UTC"}, value)
  end

  @doc """
  Generate a job.
  """
  def job_created_fixture(attrs \\ %{name: "Generate report"}) do
    {:ok, job} =
      attrs
      |> Jobs.create_job()

    job
  end

  @doc """
  Generates a UTC date to be used in a job.
  """
  def utc_date_fixture(amount \\ 1, unit \\ :day) do
    utc_date =
      DateTime.utc_now()
      |> DateTime.add(amount, unit)
      |> DateTime.truncate(:second)

    utc_date
  end

  def job_scheduled_fixture(attrs \\ %{scheduled_at: utc_date_fixture()}) do
    {:ok, job} =
      job_created_fixture()
      |> Jobs.schedule_job(attrs)

    job
  end

  def job_queued_fixture() do
    {:ok, job} =
      job_scheduled_fixture()
      |> Jobs.queue_job()

    job
  end
end

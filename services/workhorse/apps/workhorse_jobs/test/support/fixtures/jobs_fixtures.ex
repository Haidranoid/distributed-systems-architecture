defmodule WorkhorseJobs.JobsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `WorkhorseJobs.Jobs` context.
  """

  alias WorkhorseJobs.Jobs

  def utc_datetime?(value) do
    match?(%DateTime{time_zone: "Etc/UTC"}, value)
  end

  @doc """
  Generate a job.
  """
  def job_created_fixture(attrs \\ %{}) do
    default_attrs = %{
      event_id: Ecto.UUID.generate(),
      task: "publish_post",
      payload: %{
        post_id: 123,
        scheduled_at: "2026-12-20T15:00:00Z"
      }
    }

    attrs = Map.merge(default_attrs, attrs)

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

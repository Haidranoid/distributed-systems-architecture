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
  def created_job_fixture(attrs \\ %{}) do
    default_attrs = %{
      task: "publish_post",
      scheduled_at: generate_utc_datetime(),
      payload: %{
        post_id: 123,
        scheduled_at: generate_utc_datetime()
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
  def generate_utc_datetime(amount \\ 1, unit \\ :day) do
    utc_date =
      DateTime.utc_now()
      |> DateTime.add(amount, unit)
      |> DateTime.truncate(:second)

    utc_date
  end

  def queued_job_fixture do
    {:ok, job} =
      created_job_fixture()
      |> Jobs.queue_job()

    job
  end
end

defmodule WorkhorseWorkers.Schedulers do
  @moduledoc false

  alias WorkhorseJobs.Jobs
  alias WorkhorseWorkers.Schedulers.JobsScheduler

  @supervisor WorkhorseWorkers.Schedulers.DynamicSupervisor

  def start(:jobs) do
    recover_started_jobs()
    DynamicSupervisor.start_child(@supervisor, JobsScheduler)
  end

  defp recover_started_jobs do
    Jobs.list_jobs_started()
    |> Enum.each(&Jobs.fail_job/1)
  end
end

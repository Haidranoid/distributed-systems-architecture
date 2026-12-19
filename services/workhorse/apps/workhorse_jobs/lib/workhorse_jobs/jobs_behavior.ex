defmodule WorkhorseJobs.JobsBehavior do
  alias WorkhorseJobs.Jobs.Job

  @callback list_jobs() :: [%Job{}]
  @callback get_job!(term()) :: %Job{} | Ecto.NoResultsError
end

defmodule WorkhorseServiceSchedulers.Scheduler do
  use GenServer

  @interval :timer.seconds(10)

  # Client API

  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  # Server Callbacks

  @impl true
  def init(_opts) do
    schedule_work()

    {:ok, %{}}
  end

  @impl true
  def handle_info(:work, state) do
    now = 
     DateTime.utc_now()
     |> DateTime.truncate(:second)
     
    IO.puts("#{now}: " <> "Scheduler cycle executed")

    schedule_work()

    {:noreply, state}
  end

  # Private functions

  defp schedule_work do
    Process.send_after(self(), :work, @interval)
  end
end

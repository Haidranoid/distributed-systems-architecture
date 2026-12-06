defmodule WorkhorseServiceJobs.Jobs.Status do
  @type t :: :created | :scheduled | :canceled | :running | :failure | :success

  @status [:created, :scheduled, :canceled, :running, :failure, :success]
  # @status_as_strings Enum.map(@status, &Atom.to_string/1)

  for status <- @status do
    @spec unquote(status)() :: t()
    def unquote(status)(), do: unquote(status)
  end

  @doc """
  Returns all valid job statuses
  """
  @spec all() :: [t()]
  def all, do: @status

  @doc """
  Converts a list of status strings into valid status atoms, ignoring invalid ones.
  """
  @spec from_strings([String.t()]) :: [t()]
  def from_strings(statuses) when is_list(statuses) do
    Enum.flat_map(statuses, fn status ->
      case Ecto.Enum.cast_value(WorkhorseServiceJobs.Jobs.Job, :status, status) do
        {:ok, valid_atom} -> [valid_atom]
        :error -> []
      end
    end)
  end

  # def valid?(status) when is_atom(status), do: status in @status

  # def valid?(status) when is_list(status) do
  #  Enum.all?(status, &valid?/1)
  # end

  # def from_strings(status) when is_list(status) do
  #  status
  #  |> Enum.filter(&(&1 in @status_as_strings))
  #  |> Enum.map(&String.to_existing_atom/1)
  # end
end

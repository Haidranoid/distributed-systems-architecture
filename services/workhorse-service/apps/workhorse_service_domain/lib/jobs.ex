defmodule WorkhorseServiceDomain.Jobs do
  @moduledoc """
  The WorkhorseServiceDomain.Jobs context.
  """
  alias WorkhorseServiceDomain.Jobs.Statuses
  alias WorkhorseServiceDomain.Jobs.Transitions

  @spec all_statuses() :: [Statuses.t()]
  def all_statuses, do: Statuses.all()

  @spec valid_status?(term()) :: boolean()
  def valid_status?(status), do: Statuses.valid?(status)

  @spec all_transitions() :: Transitions.t()
  def all_transitions(), do: Transitions.all()

  @spec valid_transition?(term()) :: boolean()
  def valid_transition?(status), do: Transitions.valid?(status)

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
  @spec cast_status(String.t() | [String.t()] | term()) :: [Statuses.t()]
  def cast_status(status) when is_binary(status), do: validate_status(status)

  def cast_status(list_status) when is_list(list_status),
    do: Enum.flat_map(list_status, &cast_status/1)

  def cast_status(_), do: []

  # TODO 
  defp validate_status(status) when is_binary(status) do
    case Ecto.Enum.cast_value(Job, :status, status) do
      {:ok, valid_atom} -> [valid_atom]
      :error -> []
    end
  end

  @spec transitions_from(term()) :: [Statuses.t()]
  def transitions_from(status), do: Map.get(Transitions.all(), status, [])

  @spec can_transition?(Transitions.t(), Transitions.t()) :: boolean()
  def can_transition?(current, target) do
    Statuses.valid?(current) and transitions_from(current) |> Enum.member?(target)
  end
end

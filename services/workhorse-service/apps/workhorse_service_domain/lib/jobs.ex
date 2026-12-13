defmodule WorkhorseServiceDomain.Jobs do
  @moduledoc """
  The WorkhorseServiceDomain.Jobs context.
  """
  alias WorkhorseServiceDomain.Jobs.Statuses
  alias WorkhorseServiceDomain.Jobs.Transitions

  #########################################################
  ### statuses
  #########################################################
  @spec all_statuses() :: [Statuses.t()]
  def all_statuses, do: Statuses.all()

  @spec valid_status?(term()) :: boolean()
  def valid_status?(status), do: status in all_statuses()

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
  @spec cast_status(String.t()) :: [Statuses.t()]
  def cast_status(status) when is_binary(status), do: to_status(status)

  @spec cast_status([String.t()]) :: [Statuses.t()]
  def cast_status(statuses) when is_list(statuses),
    do: Enum.flat_map(statuses, &cast_status/1)

  @spec cast_status(term()) :: [Statuses.t()]
  def cast_status(_), do: []

  @spec to_status(String.t()) :: [Statuses.t()]
  defp to_status(status) when is_binary(status) do
    status
    |> String.to_atom()
    |> then(fn atom ->
      atom in all_statuses()
    end)
  end

  #########################################################
  ### Transitions
  #########################################################
  @spec all_transitions() :: Transitions.t()
  def all_transitions(), do: Transitions.all()

  @spec valid_transition?(term()) :: boolean()
  def valid_transition?(status), do: status in all_transitions()

  @spec transitions_from(term()) :: [Statuses.t()]
  def transitions_from(status), do: Map.get(Transitions.all(), status, [])

  @spec can_transition?(Transitions.t(), Transitions.t()) :: boolean()
  def can_transition?(current, target) do
    valid_status?(current) and transitions_from(current) |> Enum.member?(target)
  end
end

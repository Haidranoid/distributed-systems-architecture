defmodule WorkhorseServiceDomain.Jobs do
  @moduledoc """
  The WorkhorseServiceDomain.Jobs context.
  """
  alias WorkhorseServiceDomain.Jobs.Statuses
  alias WorkhorseServiceDomain.Jobs.Transitions

  #########################################################
  ### statuses
  #########################################################
  @spec statuses() :: [Statuses.t()]
  def statuses, do: Statuses.all()

  @spec valid_status?(term()) :: boolean()
  def valid_status?(status), do: status in statuses()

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
  def to_status(status) when is_binary(status) do
    case Enum.find(statuses(), &(Atom.to_string(&1) == status)) do
      nil -> []
      valid_status -> [valid_status]
    end
  end

  #########################################################
  ### Transitions
  #########################################################
  @spec transitions() :: Transitions.t()
  def transitions(), do: Transitions.all()

  @spec transitions_from(term()) :: [Statuses.t()]
  def transitions_from(status), do: Map.get(transitions(), status, [])

  @spec can_transition?(term(), term()) :: boolean()
  def can_transition?(current, target) do
    valid_status?(current) and Enum.member?(transitions_from(current), target)
  end
end

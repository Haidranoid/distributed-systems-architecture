defmodule WorkhorseCore.Contracts.Messaging.KafkaEvent do
  @moduledoc false

  alias WorkhorseCore.Contracts.Messaging.EventEnvelope

  @callback from_envelope(EventEnvelope.t()) :: {:ok, struct()} | {:error, term()}
end

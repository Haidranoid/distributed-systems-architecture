defmodule WorkhorseService.Contracts.Messaging.KafkaEvent do
  @moduledoc false

  alias WorkhorseService.Contracts.Messaging.EventEnvelope

  @callback from_envelope(EventEnvelope.t()) :: {:ok, struct()} | {:error, term()}
end

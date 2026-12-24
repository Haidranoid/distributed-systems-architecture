defmodule WorkhorseService.Contracts.Messaging.Kafka.Events.EventBehavior do
  alias WorkhorseService.Contracts.Messaging.Kafka.EventEnvelope

  @callback from_envelope(EventEnvelope.t()) :: {:ok, struct()} | {:error, term()}
end

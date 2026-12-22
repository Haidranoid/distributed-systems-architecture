defmodule WorkhorseService.Messaging.Kafka.Contracts.KafkaEventBehavior do
  alias WorkhorseService.Messaging.Kafka.Contracts.EventEnvelope

  @callback from_envelope(EventEnvelope.t()) :: {:ok, struct()} | {:error, term()}
end

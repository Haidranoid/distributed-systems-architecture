defmodule WorkhorseService.Messaging.Kafka.Contracts.KafkaEvent do
  @moduledoc false

  alias WorkhorseService.Messaging.Kafka.Contracts.EventEnvelope

  @callback from_envelope(EventEnvelope.t()) :: {:ok, struct()} | {:error, term()}
end

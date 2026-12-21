defmodule WorkhorseService.Messaging.Kafka.Contracts.EventBehavior do
  @callback from_map(map()) :: {:ok, struct()} | {:error, term()}
end

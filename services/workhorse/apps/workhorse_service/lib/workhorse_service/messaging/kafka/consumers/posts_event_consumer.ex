defmodule WorkhorseService.Messaging.Kafka.Consumers.PostsEventConsumer do
  @config_app :workhorse_service

  use Broadway

  alias Broadway.Message
  alias WorkhorseService.Messaging.Kafka.Events.PostPublicationScheduledEvent
  alias WorkhorseService.Messaging.Kafka.Contracts.Topics

  def start_link(_opts) do
    Broadway.start_link(__MODULE__,
      name: __MODULE__,
      producer: [
        module: {
          BroadwayKafka.Producer,
          [
            hosts: Application.fetch_env!(@config_app, :kafka_hosts),
            group_id: Application.fetch_env!(@config_app, :kafka_group_id),
            topics: [Topics.posts_topic()]
          ]
        },
        concurrency: Application.fetch_env!(@config_app, :kafka_concurrency)
      ],
      processors: [
        default: [concurrency: Application.fetch_env!(@config_app, :kafka_concurrency)]
      ]
    )
  end

  @impl true
  def handle_message(_processor, %Message{} = message, _context) do
    with {:ok, map} <- Jason.decode(message.data),
         {:ok, event} <- deserialize_event(map) do
      IO.inspect(event, label: "Kafka event received")
      message
    end
  end

  defp deserialize_event(%{"eventType" => event_type} = map) do
    case event_type do
      "PostPublicationScheduledEvent" ->
        PostPublicationScheduledEvent.from_map(map)

      _ ->
        {:error, {:invalid_event, event_type}}
    end
  end

  defp deserialize_event(_map), do: {:error, :invalid_event}
end

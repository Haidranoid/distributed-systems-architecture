defmodule WorkhorseService.Messaging.Kafka.Consumers.PostsEventConsumer do
  use Broadway

  alias Broadway.Message
  alias WorkhorseJobs.Jobs
  alias WorkhorseService.Messaging.Kafka.Events.PostPublicationScheduledEvent
  alias WorkhorseService.Messaging.Kafka.Contracts.Topics
  require Logger

  @config_app :workhorse_service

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
         {:ok, event} <- deserialize_event(map),
         {:ok, job} <- process_event(event) do
      IO.inspect(job, label: "Job created and scheduled")
      message
    else
      {:error, reason} ->
        Logger.error("Failed to process Kafka message: #{inspect(reason)}")
        Message.failed(message, reason)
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

  defp process_event(%PostPublicationScheduledEvent{} = event) do
    with {:ok, scheduled_at, _offset} <- DateTime.from_iso8601(event.scheduled_at) do
      attrs = %{
        event_id: event.event_id,
        task: "publish_post",
        payload: %{
          post_id: event.post_id
        }
      }

      Jobs.create_scheduled_job(attrs, %{scheduled_at: scheduled_at})
    end
  end
end

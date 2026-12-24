defmodule WorkhorseService.Messaging.Kafka.Consumers.PostsEventConsumer do
  @moduledoc """
  PostPublicationScheduledEvent
  """
  use Broadway

  alias Broadway.Message
  alias WorkhorseJobs.Jobs
  alias WorkhorseService.Contracts.Messaging.Kafka.Events.EventEnvelope
  alias WorkhorseService.Contracts.Messaging.Kafka.Topics
  alias WorkhorseService.Messaging.Kafka.Events.PostPublicationScheduledEvent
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
    with {:ok, json_map} <- Jason.decode(message.data),
         {:ok, event_envelope} <- deserialize_envelope(json_map),
         {:ok, event} <- deserialize_event(event_envelope),
         {:ok, job} <- process_event(event) do
      IO.inspect(job, label: "Job created and scheduled")
      message
    else
      {:error, reason} ->
        Logger.error("Failed to process Kafka message: #{inspect(reason)}")
        Message.failed(message, reason)
    end
  end

  defp deserialize_envelope(json_map), do: EventEnvelope.from_json_map(json_map)

  defp deserialize_event(%EventEnvelope{} = event) do
    case event.event_type do
      "PostPublicationScheduledEvent" ->
        with {:ok, payload} <- PostPublicationScheduledEvent.from_envelope(event) do
          {:ok, %{event | payload: payload}}
        end

      _ ->
        {:error, {:invalid_event, event.event_type}}
    end
  end

  defp process_event(%EventEnvelope{payload: %PostPublicationScheduledEvent{} = payload}) do
    with {:ok, scheduled_at, _offset} <- DateTime.from_iso8601(payload.scheduled_at) do
      attrs = %{
        task: "publish_post",
        payload: %{
          post_id: payload.post_id
        },
        scheduled_at: scheduled_at
      }

      Jobs.create_job(attrs)
    end
  end
end

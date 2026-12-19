package org.dsa.shared.core.messaging.events;

import lombok.Builder;

import java.time.Instant;
import java.util.UUID;

@Builder
public record PostPublicationScheduledEvent(
    UUID eventId,
    Instant occurredAt,
    Long postId,
    Instant scheduledAt)
    implements PostEvent {
}

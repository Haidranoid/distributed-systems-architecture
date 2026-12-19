package org.dsa.shared.core.messaging.events;

import lombok.Builder;

import java.time.Instant;
import java.util.UUID;

@Builder
public record AccountUpdatedEvent(
    UUID eventId,
    Instant occurredAt,
    Long accountId,
    String username,
    String email)
    implements AccountEvent {
}

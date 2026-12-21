package org.dsa.shared.core.messaging.kafka.event.posts;

import lombok.*;

@Data
@SuperBuilder
@NoArgsConstructor
@EqualsAndHashCode(callSuper = true)
@ToString(callSuper = true)
public class PostPublicationScheduledEvent extends PostEvent {
}

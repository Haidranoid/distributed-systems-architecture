package org.dsa.shared.core.messaging.kafka.event.posts;

import lombok.*;
import org.dsa.shared.core.messaging.kafka.contract.Event;

@Data
@SuperBuilder
@NoArgsConstructor
@EqualsAndHashCode(callSuper = true)
@ToString(callSuper = true)
public class PostEvent extends Event {
  private Long postId;
}

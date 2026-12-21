package org.dsa.shared.core.messaging.kafka.event.auth;

import lombok.*;

@Data
@SuperBuilder
@NoArgsConstructor
@EqualsAndHashCode(callSuper = true)
@ToString(callSuper = true)
public class UserLoggedInEvent extends AuthEvent {
}

package org.dsa.shared.core.messaging.kafka.contract;

import lombok.AccessLevel;
import lombok.NoArgsConstructor;

@NoArgsConstructor(access = AccessLevel.PRIVATE)
public final class Topic {
  public static final String AUTHENTICATION_TOPIC = "authentication_topic";
  public static final String ACCOUNTS_TOPIC = "accounts_topic";
}

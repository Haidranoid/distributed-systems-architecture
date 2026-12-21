package org.dsa.services.authenticationservice.messaging.producer;

import lombok.RequiredArgsConstructor;
import org.dsa.shared.core.messaging.kafka.event.auth.AuthEvent;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Component;

import static org.dsa.shared.core.messaging.kafka.contracts.KafkaTopic.AUTHENTICATION_SERVICE_TOPIC;


@Component
@RequiredArgsConstructor
public class AuthEventProducer {

  private final KafkaTemplate<String, AuthEvent> kafkaTemplate;

  public void publish(AuthEvent event) {
    final String eventId = event.getEventId().toString();
    kafkaTemplate.send(AUTHENTICATION_SERVICE_TOPIC, eventId, event);
  }
}

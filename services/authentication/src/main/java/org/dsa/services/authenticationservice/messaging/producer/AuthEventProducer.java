package org.dsa.services.authenticationservice.messaging.producer;

import lombok.RequiredArgsConstructor;
import org.dsa.shared.core.messaging.kafka.contracts.KafkaProducerTopic;
import org.dsa.shared.core.messaging.kafka.event.auth.AuthEvent;
import org.dsa.shared.core.messaging.kafka.producer.KafkaEventProducer;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class AuthProducer {

  private final KafkaTemplate<String, AuthEvent> kafkaTemplate;

  public void publishAuthEvent() {
    kafkaTemplate.send()
  }

  public AuthProducer(KafkaTemplate<String, AuthEvent> kafkaTemplate) {
    super(KafkaProducerTopic.AUTHENTICATION_SERVICE_TOPIC, kafkaTemplate);
  }
}

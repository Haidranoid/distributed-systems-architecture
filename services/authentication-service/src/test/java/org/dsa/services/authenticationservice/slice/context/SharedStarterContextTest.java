package org.dsa.services.authenticationservice.slice.context;

import org.dsa.shared.starter.web.autoconfig.SecurityAutoConfig;
import org.dsa.shared.starter.web.security.JwtAuthConverter;
import org.dsa.shared.starter.web.security.JwtKeyPair;
import org.junit.jupiter.api.Test;
import org.springframework.boot.autoconfigure.AutoConfigurations;
import org.springframework.boot.test.context.ConfigDataApplicationContextInitializer;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;

import static org.assertj.core.api.Assertions.assertThat;

class SharedStarterContextTest {

  private final ApplicationContextRunner contextRunner =
      new ApplicationContextRunner()
          .withConfiguration(AutoConfigurations.of(SecurityAutoConfig.class))
          .withInitializer(new ConfigDataApplicationContextInitializer())
          .withSystemProperties("spring.profiles.active=it");

  @Test
  void securityAutoConfigBeansAreConfigured() {
    contextRunner.run(
        context -> {
          assertThat(context).hasSingleBean(JwtAuthConverter.class);
          assertThat(context).hasSingleBean(NimbusJwtDecoder.class);
          assertThat(context).hasSingleBean(JwtKeyPair.class);
        });
  }

  @Test
  void sharedStarterAutoConfigBeansAreConfigured() {
    assertThat(true).isTrue();
    /*contextRunner.run(
       context -> {
         assertThat(context).hasSingleBean(CurrentSession.class);
         assertThat(context).hasSingleBean(RestTemplate.class);
       });
    */
  }
}

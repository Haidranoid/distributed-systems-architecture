package org.dsa.shared.starter.web.autoconfig;

import lombok.RequiredArgsConstructor;
import org.dsa.shared.core.properties.JwtProperties;
import org.dsa.shared.starter.web.security.*;
import org.springframework.boot.autoconfigure.AutoConfiguration;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;

@EnableConfigurationProperties(JwtProperties.class)
@AutoConfiguration
@RequiredArgsConstructor
public class SecurityAutoConfig {

  private final JwtProperties jwtProperties;

  @Bean
  public AuthSession authSession() {
    return new AuthSession();
  }

  @Bean
  public JwtAuthConverter jwtAuthConverter() {
    return new JwtAuthConverter();
  }

  @Bean
  public NimbusJwtDecoder nimbusJwtDecoder(JwtKeyPair jwtKeyPair) throws Exception {
    return new JwtDecoder(jwtProperties.issuer(), "", jwtKeyPair.getPublicKey())
        .getNimbusJwtDecoder();
  }

  @Bean
  public JwtKeyPair jwtKeyPair() {
    return new JwtKeyPair(
        jwtProperties.algorithm(),
        jwtProperties.signing().privateKey(),
        jwtProperties.verification().publicKey()
    );
  }

  @Bean
  public JwtSigner jwtSigner(JwtKeyPair jwtKeyPair) throws Exception {
    return new JwtSigner(
        jwtKeyPair.getPrivateKey(),
        jwtProperties.issuer(),
        jwtProperties.audience(),
        jwtProperties.accessTokenExpiration(),
        jwtProperties.refreshTokenExpiration()
    );
  }
}

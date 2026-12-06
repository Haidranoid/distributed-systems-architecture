package org.dsa.shared.starter.web.utils;

import lombok.Getter;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.jwt.*;

import java.security.PublicKey;
import java.security.interfaces.RSAPublicKey;
import java.util.List;

@Getter
public class JsonWebTokenDecoder {
  private final NimbusJwtDecoder nimbusDecoder;

  public JsonWebTokenDecoder(String issuer, String expectedAudience, PublicKey publicKey) {
    this.nimbusDecoder = this.generateNimbusJwtDecoder(issuer, expectedAudience, publicKey);
  }

  private NimbusJwtDecoder generateNimbusJwtDecoder(
      String issuer,
      String expectedAudience,
      PublicKey publicKey
  ) {
    NimbusJwtDecoder decoder =
        NimbusJwtDecoder.withPublicKey((RSAPublicKey) publicKey).build();

    OAuth2TokenValidator<Jwt> issuerValidator =
        JwtValidators.createDefaultWithIssuer(issuer);

    OAuth2TokenValidator<Jwt> audienceValidator =
        new JwtClaimValidator<List<String>>(JwtClaimNames.AUD,
            aud -> aud.contains(expectedAudience)
        );

    decoder.setJwtValidator(
        new DelegatingOAuth2TokenValidator<>(
            issuerValidator,
            audienceValidator
        )
    );

    return decoder;
  }
}

package org.dsa.shared.starter.web.security;

import lombok.Data;
import lombok.RequiredArgsConstructor;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.jwt.*;

import java.security.PublicKey;
import java.security.interfaces.RSAPublicKey;
import java.util.List;

@Data
@RequiredArgsConstructor
public class JwtDecoder {

  private final String issuer;
  private final String expectedAudience;
  private final PublicKey publicKey;

  public NimbusJwtDecoder getNimbusJwtDecoder() {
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

package org.dsa.shared.starter.web.security;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.SignatureAlgorithm;
import lombok.Data;
import lombok.RequiredArgsConstructor;

import java.security.KeyFactory;
import java.security.PrivateKey;
import java.security.PublicKey;
import java.security.spec.PKCS8EncodedKeySpec;
import java.security.spec.X509EncodedKeySpec;
import java.util.Base64;

@Data
@RequiredArgsConstructor
public class JwtKeyPair {

  private final String signatureAlgorithmPlain;
  private final String privateKeyPlain;
  private final String publicKeyPlain;

  public PrivateKey getPrivateKey() throws Exception {
    byte[] decoded = decode(privateKeyPlain);

    return keyFactory().generatePrivate(new PKCS8EncodedKeySpec(decoded));
  }

  public PublicKey getPublicKey() throws Exception {
    byte[] decoded = decode(publicKeyPlain);

    return keyFactory().generatePublic(new X509EncodedKeySpec(decoded));
  }

  private KeyFactory keyFactory() throws Exception {
    String jcaName = signatureAlgorithm().getId(); // RS256, ES256, etc.
    String keyType = jcaName.startsWith("ES") ? "EC" : "RSA";

    return KeyFactory.getInstance(keyType);
  }

  private SignatureAlgorithm signatureAlgorithm() {
    return (SignatureAlgorithm) Jwts.SIG.get().get(signatureAlgorithmPlain);
  }

  // PEM/Base64
  private byte[] decode(String key) {
    return Base64.getDecoder()
        .decode(
            key.replaceAll("-----BEGIN(.*?)-----", "")
                .replaceAll("-----END(.*?)-----", "")
                .replaceAll("\\s", ""));
  }
}

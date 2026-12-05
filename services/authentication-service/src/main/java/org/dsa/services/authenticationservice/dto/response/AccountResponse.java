package org.dsa.services.authenticationservice.dto.response;

import lombok.Builder;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import org.dsa.shared.core.contracts.Roles;
import org.jspecify.annotations.NonNull;

@Builder
public record AccountResponse(
    Long id, String username, String firstName, String lastName, String email, Roles roles) {
  @Override
  public @NonNull String toString() {
    return new ToStringBuilder(this, ToStringStyle.SHORT_PREFIX_STYLE)
        .append("id", id)
        .append("username", username)
        .append("firstName", firstName)
        .append("lastName", lastName)
        .append("email", email)
        .append("roles", roles)
        .toString();
  }
}

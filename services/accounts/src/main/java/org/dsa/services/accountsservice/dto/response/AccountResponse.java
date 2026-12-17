package org.dsa.services.accountsservice.dto.response;

import com.google.common.base.MoreObjects;
import lombok.Builder;
import org.dsa.shared.core.contracts.Roles;
import org.jspecify.annotations.NonNull;

@Builder
public record AccountResponse(
    Long id, String username, String firstName, String lastName, String email, Roles roles) {
  @Override
  public @NonNull String toString() {
    return MoreObjects.toStringHelper(this)
        .add("id", id)
        .add("username", username)
        .add("firstName", firstName)
        .add("lastName", lastName)
        .add("email", email)
        .add("roles", roles)
        .toString();
  }
}

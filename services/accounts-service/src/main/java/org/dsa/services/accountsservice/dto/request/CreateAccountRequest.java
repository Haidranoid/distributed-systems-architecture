package org.dsa.services.accountsservice.dto.request;

import com.google.common.base.MoreObjects;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Builder;
import org.dsa.shared.core.contracts.Roles;
import org.jspecify.annotations.NonNull;

@Builder
public record CreateAccountRequest(
    @NotBlank String username,
    @NotBlank String firstName,
    @NotBlank String lastName,
    @NotBlank @Email String email,
    @NotBlank String password,
    @NotNull Roles roles) {
  @Override
  public @NonNull String toString() {
    return MoreObjects.toStringHelper(this)
        .add("username", username)
        .add("firstName", firstName)
        .add("lastName", lastName)
        .add("email", email)
        .add("password", "[PROTECTED]")
        .add("roles", roles)
        .toString();
  }
}

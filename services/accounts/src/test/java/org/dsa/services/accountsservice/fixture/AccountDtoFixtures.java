package org.dsa.services.accountsservice.fixture;

import org.dsa.services.accountsservice.dto.request.CreateAccountRequest;
import org.dsa.services.accountsservice.dto.request.UpdateAccountPasswordRequest;
import org.dsa.services.accountsservice.dto.request.UpdateAccountRequest;
import org.dsa.services.accountsservice.dto.request.VerifyAccountCredentialsRequest;
import org.dsa.services.accountsservice.dto.response.AccountResponse;
import org.dsa.shared.core.contracts.Roles;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class AccountDtoFixtures {

  public static AccountResponse meAccountResponseDto(Long id) {
    return AccountResponse.builder()
        .id(id)
        .username("ronald")
        .email("ronald@email.com")
        .firstName("Ronald")
        .lastName("Flag")
        .roles(Roles.USER)
        .build();
  }

  public static AccountResponse currentSessionDto(Long id) {
    return AccountResponse.builder()
        .id(id)
        .username("ronald")
        .email("ronald@email.com")
        .firstName("Ronald")
        .lastName("Flag")
        .roles(Roles.USER)
        .build();
  }

  public static List<AccountResponse> emptyAccountResponseDtoList() {
    return Collections.emptyList();
  }

  public static AccountResponse adminAccountResponseDto(Long id) {
    return AccountResponse.builder()
        .id(id)
        .username("admin")
        .email("admin@email.com")
        .firstName("Steve")
        .lastName("Rogers")
        .roles(Roles.ADMIN)
        .build();
  }

  public static CreateAccountRequest createAdminAccountDto() {
    return CreateAccountRequest.builder()
        .username("admin")
        .firstName("Steve")
        .lastName("Rogers")
        .email("admin@email.com")
        .password("<PASSWORD>")
        .roles(Roles.ADMIN)
        .build();
  }

  public static VerifyAccountCredentialsRequest authenticateAccountDto() {
    return VerifyAccountCredentialsRequest.builder()
        .username("admin")
        .password("<PASSWORD>")
        .build();
  }

  public static CreateAccountRequest createManagerAccountDto() {
    return CreateAccountRequest.builder()
        .username("manager")
        .firstName("Black")
        .lastName("Widow")
        .email("manager@email.com")
        .password("<PASSWORD>")
        .roles(Roles.MANAGER)
        .build();
  }

  public static UpdateAccountRequest updateAccountDtoOne() {
    return UpdateAccountRequest.builder()
        .firstName("Steve")
        .lastName("Rogers")
        .email("manager@email.com")
        // .password("<PASSWORD>")
        .roles(Roles.ADMIN)
        .build();
  }

  public static AccountResponse updatedAccountDtoOne(Long id) {
    return AccountResponse.builder()
        .id(id)
        .username("updatedAccount")
        .firstName("Steve")
        .lastName("Rogers")
        .email("manager@email.com")
        .roles(Roles.ADMIN)
        .build();
  }

  public static UpdateAccountPasswordRequest changePasswordAccountDto() {
    return UpdateAccountPasswordRequest.builder()
        .currentPassword("<PASSWORD>")
        .confirmationPassword("<PASSWORD>")
        .newPassword("<NEW-PASSWORD>")
        .build();
  }

  public static VerifyAccountCredentialsRequest authenticateAdminAccountDto() {
    return VerifyAccountCredentialsRequest.builder()
        .username("admin")
        .password("<PASSWORD>")
        .build();
  }

  public static List<AccountResponse> twoAccountResponseDto() {
    List<AccountResponse> accountsDto = new ArrayList<>();

    accountsDto.add(AccountDtoFixtures.adminAccountResponseDto(1L));
    accountsDto.add(AccountDtoFixtures.adminAccountResponseDto(2L));

    return accountsDto;
  }
}

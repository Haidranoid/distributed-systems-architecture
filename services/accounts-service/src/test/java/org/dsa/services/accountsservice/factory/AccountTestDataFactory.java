package org.dsa.services.accountsservice.factory;

import net.datafaker.Faker;
import org.dsa.services.accountsservice.entity.Account;
import org.dsa.shared.core.contracts.Roles;

public class AccountTestDataFactory {

  private static final Faker faker = new Faker();

  public static Account randomAccount() {
    return Account.builder()
        .id(faker.number().randomNumber())
        .username(faker.credentials().username())
        .email(faker.internet().emailAddress())
        .password(faker.credentials().password())
        .firstName(faker.name().firstName())
        .lastName(faker.name().lastName())
        .roles(Roles.USER)
        .build();
  }
}

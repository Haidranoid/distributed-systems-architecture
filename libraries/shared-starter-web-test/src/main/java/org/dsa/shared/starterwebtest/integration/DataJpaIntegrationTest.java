package org.dsa.shared.starterwebtest.integration;

import org.dsa.shared.starterwebtest.annotations.IntegrationEnvironment;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;

@DataJpaTest
@IntegrationEnvironment
public abstract class DataJpaIntegrationTest {}

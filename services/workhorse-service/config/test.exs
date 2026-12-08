import Config

# Configure your database
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.
config :workhorse_service, WorkhorseService.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "workhorse_service_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  # pool_size: System.schedulers_online() * 2
  pool_size: 4

config :workhorse_service_jobs, WorkhorseServiceJobs.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "workhorse_service_jobs_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  # pool_size: System.schedulers_online() * 2
  pool_size: 8

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :workhorse_service_web, WorkhorseServiceWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "CD7nY5ifKPwHj8rCnfADoIJTr0tkcUmk+d8NMjppL4oeaaHaPpsk2lNnp4Hr+EDL",
  server: false

# Print only warnings and errors during test
config :logger, level: :warning

# In test we don't send emails
config :workhorse_service, WorkhorseService.Mailer, adapter: Swoosh.Adapters.Test

# Disable swoosh api client as it is only required for production adapters
config :swoosh, :api_client, false

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Sort query params output of verified routes for robust url comparisons
config :phoenix,
  sort_verified_routes_query_params: true

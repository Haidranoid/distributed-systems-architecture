defmodule WorkhorseJobs.MixProject do
  use Mix.Project

  def project do
    [
      app: :workhorse_jobs,
      version: "0.1.0",
      build_path: "../../_build",
      config_path: "../../config/config.exs",
      deps_path: "../../deps",
      lockfile: "../../mix.lock",
      elixir: "~> 1.20",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps()
    ]
  end

  # Configuration for the OTP application
  #
  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      mod: {WorkhorseJobs.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  # Specifies which paths to compile per environment
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:ecto_sql, "~> 3.13"},
      {:postgrex, ">= 0.0.0"},
      {:jason, "~> 1.4"},
      # {:dep_from_hexpm, "~> 0.3.0"},
      # {:dep_from_git, git: "https://github.com/elixir-lang/my_dep.git", tag: "0.1.0"},
      # {:sibling_app_in_umbrella, in_umbrella: true}
      {:workhorse_domain, in_umbrella: true}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      setup: ["deps.get", "ecto.setup"],
      "ecto.setup": ["ecto.create", "ecto.migrate", "run priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      test: ["ecto.create --quiet", "ecto.migrate --quiet", "test"],
      "setup.test": [
        "cmd env MIX_ENV=test mix ecto.create -r WorkhorseJobs.Repo",
        "cmd env MIX_ENV=test mix ecto.migrate -r WorkhorseJobs.Repo"
      ]
      # MIX_ENV=test mix ecto.create -r WorkhorseJobs.Repo
      # MIX_ENV=test mix ecto.migrate -r WorkhorseJobs.Repo
      # MIX_ENV=test mix test -r WorkhorseJobs.Repo
    ]
  end
end

defmodule Orbit.MixProject do
  use Mix.Project

  def project do
    [
      app: :orbit,
      version: "0.1.0",
      elixir: "~> 1.20",
      elixirc_paths: elixirc_paths(Mix.env()),
      elixirc_options: [module_definition: :interpreted],
      start_permanent: Mix.env() == :prod,
      listeners: [Phoenix.CodeReloader],
      aliases: aliases(),
      deps: deps(),
      dialyzer: [
        plt_add_apps: [:mix, :laboratory]
      ],
      test_coverage: [tool: LcovEx]
    ]
  end

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {Orbit.Application, []},
      included_applications: [:laboratory],
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  def cli do
    [preferred_envs: [test_all: :test]]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Specifies your project dependencies.
  #
  # Type `mix help deps` for examples and options.
  defp deps do
    [
      {:bandit, "== 1.15.0"},
      {
        :broadway_kinesis,
        github: "mbta/broadway_kinesis", ref: "344a12796ce7f7b7f038364b0bbcfc4e9a840c92"
      },
      {:castore, "1.0.22"},
      # used by ex_aws to parse AWS CLI settings/credentials
      {:configparser_ex, "== 5.0.1", only: :dev},
      # Needed by laboratory for prod build
      {:cowboy, "== 2.21.0"},
      {:credo, "1.7.19", only: [:dev, :test], runtime: false},
      {:csv, "3.2.2"},
      {:dialyxir, "== 1.4.9", only: [:dev, :test], runtime: false},
      {:diskusage_logger, "== 2.0.0", only: :prod},
      {:dns_cluster, "== 0.3.1"},
      {:ehmon, github: "mbta/ehmon", only: :prod},
      {:ecto_sql, "== 3.15.0"},
      {:ex_aws, "== 2.8.3"},
      {:ex_aws_rds, "2.0.2"},
      {:ex_aws_s3, "== 2.6.1"},
      {:ex_machina, "2.8.2", only: :test},
      {:finch, "== 0.25.0"},
      {:floki, "== 0.38.5", only: :test},
      {:guardian, "== 2.5.0"},
      {:guardian_phoenix, "2.0.1"},
      {:heroicons,
       github: "tailwindlabs/heroicons",
       tag: "v2.2.0",
       sparse: "optimized",
       app: false,
       compile: false,
       depth: 1},
      {:highlander, "0.2.1"},
      {:jason, "1.4.5"},
      {:laboratory, [github: "mbta/laboratory", ref: "2d9ed1cf4471c0001d2f97d483a219c58158e141"]},
      {:lcov_ex, "== 0.3.6", only: [:test], runtime: false},
      {:logster, "2.0.0-rc.5"},
      {:mock, "0.3.9", only: :test},
      # https://github.com/jjh42/mock/issues/153
      # mock 0.3.9 still pins meck ~> 0.9.2, which fails to compile on OTP 29
      # (deprecated `catch` expression, escalated by meck's warnings_as_errors).
      # meck 1.x fixes it and stays API-compatible for mock's usage; override the pin.
      {:meck, "1.2.0", only: :test, override: true},
      {:oban, "== 2.24.2"},
      {:phoenix, "== 1.8.17"},
      {:phoenix_ecto, "== 4.7.1"},
      {:phoenix_html, "== 4.4.0"},
      {:phoenix_live_dashboard, "== 0.9.1"},
      {:phoenix_live_reload, "1.7.0", only: :dev},
      {:phoenix_live_view, "== 1.2.16"},
      {:postgrex, "== 0.23.0"},
      {:req, "== 0.7.5"},
      {:sentry, "== 14.1.0"},
      {:ssl_verify_fun, "== 1.1.9"},
      {:sobelow, "== 0.19.0", only: [:dev, :test], runtime: false},
      {:telemetry_metrics, "== 1.2.0"},
      {:telemetry_poller, "1.3.0"},
      {:tz, "== 0.28.4"},
      {:ueberauth, "== 0.11.0"},
      {:ueberauth_fake_oidcc,
       github: "skyqrose/ueberauth_fake_oidcc", tag: "v0.1.2", only: [:dev, :test]},
      {:ueberauth_oidcc, "== 0.5.0"}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  # For example, to install project dependencies and perform other setup tasks, run:
  #
  #     $ mix setup
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      "ecto.setup": [
        "ecto.create",
        "ecto.migrate",
        # only run seeds.exs in dev,
        if Mix.env() == :dev do
          "run priv/repo/seeds.exs"
        else
          # noop
          fn _args -> :ok end
        end
      ],
      "ecto.reset": [
        "ecto.drop",
        "ecto.setup"
      ],
      test: [
        "ecto.create --quiet",
        "ecto.migrate --quiet",
        "test"
      ],
      sobelow: ["sobelow --config"],
      # Must be separate from `test` so that you can pass args to `test`,
      # and only run `test` on those files and not `credo` on all files.
      # runs in MIX_ENV=test because of preferred_cli_env above
      test_all: [
        "test",
        "credo",
        "format --check-formatted",
        "sobelow"
        # dialyzer for some reason has to be in MIX_ENV=dev, so run it separately.
      ]
    ]
  end
end

%{
  configs: [
    %{
      name: "default",
      files: %{
        included: ["mix.exs", "apps/"],
        excluded: [
          ~r"/.elixir_ls/",
          ~r"/_build/",
          ~r"/deps/"
        ]
      },
      checks: %{
        disabled: [
          Credo.Check.Design.TagTODO
        ]
      }
    }
  ]
}

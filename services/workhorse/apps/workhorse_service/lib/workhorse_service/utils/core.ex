defmodule WorkhorseService.Utils.Core do
  @moduledoc false

  def get_static_dir do
    :workhorse_service
    |> :code.priv_dir()
    |> Path.join("static")
  end
end

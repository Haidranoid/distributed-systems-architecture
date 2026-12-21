defmodule WorkhorseService.Messaging.Utils do
  def get_static_dir do
    :workhorse_service
    |> :code.priv_dir()
    |> Path.join("static")
  end
end

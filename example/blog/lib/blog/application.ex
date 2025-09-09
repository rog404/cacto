defmodule Blog.Application do
  use Application

  def start(_type, _args) do
    children = [
      Supervisor.child_spec({Cacto.Adubo, {:blog_pool, blog_database_config()}}, id: :blog_pool_supervisor),
      Supervisor.child_spec({Cacto.Adubo, {:users_pool, users_database_config()}}, id: :users_pool_supervisor)
    ]

    opts = [strategy: :one_for_one, name: Blog.Supervisor]
    Supervisor.start_link(children, opts)
  end

  defp blog_database_config do
    [
      username: "postgres",
      password: "postgres",
      hostname: "localhost",
      database: "blog_dev",
      port: 5432,
      pool_size: 2
    ]
  end

  defp users_database_config do
    [
      username: "postgres",
      password: "postgres",
      hostname: "localhost",
      database: "users_dev",
      port: 5432,
      pool_size: 3
    ]
  end
end

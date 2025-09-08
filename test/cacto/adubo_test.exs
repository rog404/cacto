defmodule Cacto.AduboTest do
  use ExUnit.Case, async: true

  @test_config [
    hostname: "localhost",
    port: 5432,
    username: "postgres",
    password: "postgres",
    database: "postgres",
    pool_size: 3,
    timeout: 1000
  ]

  describe "preparar_solo/2" do
    test "creates pool with valid configuration" do
      pool_name = :"test_pool_#{:rand.uniform(10000)}"

      assert {:ok, pid} = Cacto.Adubo.preparar_solo(pool_name, @test_config)
      assert is_pid(pid)
      assert Process.alive?(pid)

      Cacto.Adubo.parar_fertilizacao(pool_name)
    end

    test "fails with invalid configuration" do
      pool_name = :"test_invalid_pool_#{:rand.uniform(10000)}"

      invalid_config = [
        hostname: "invalid_host",
        database: "invalid_db"
      ]

      assert {:error, _reason} = Cacto.Adubo.preparar_solo(pool_name, invalid_config)
    end
  end

  describe "fertilizar/2" do
    setup do
      pool_name = :"test_pool_#{:rand.uniform(10000)}"

      start_supervised!({Cacto.Adubo, {pool_name, @test_config}}, id: pool_name)
      {:ok, pool_name: pool_name}
    end

    test "executes function with valid connection", %{pool_name: pool_name} do
      result =
        Cacto.Adubo.fertilizar(pool_name, fn conn ->
          {:ok, %{rows: rows}} = Postgrex.query(conn, "SELECT 1 as test", [])
          rows
        end)

      assert result == [[1]]
    end
  end
end

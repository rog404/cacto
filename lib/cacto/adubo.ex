defmodule Cacto.Adubo do
  use GenServer
  require Logger

  defstruct [
    :pool_name,
    :config,
    :pool_size,
    :available,
    :in_use,
    :waiting,
    :monitors
  ]

  def start_link({pool_name, config}) do
    GenServer.start_link(__MODULE__, {pool_name, config}, name: via_tuple(pool_name))
  end

  def preparar_solo(pool_name, config) do
    start_link({pool_name, config})
  end

  def fertilizar(pool_name, fun) when is_function(fun, 1) do
    try do
      case checkout_connection(pool_name) do
        {:ok, conn} ->
          try do
            result = fun.(conn)
            return_connection(pool_name, conn)
            result
          rescue
            error ->
              mark_bad_connection(pool_name, conn)
              reraise error, __STACKTRACE__
          end

        {:error, :timeout} ->
          {:error, :pool_timeout}

        {:error, reason} ->
          {:error, reason}
      end
    catch
      :exit, {:noproc, _} ->
        {:error, :pool_not_found}

      :exit, reason ->
        {:error, {:pool_error, reason}}
    end
  end

  def checkout_connection(pool_name, timeout \\ 5000) do
    GenServer.call(via_tuple(pool_name), {:checkout, timeout}, timeout + 1000)
  end

  def return_connection(pool_name, conn) do
    GenServer.cast(via_tuple(pool_name), {:checkin, conn})
  end

  def mark_bad_connection(pool_name, conn) do
    GenServer.cast(via_tuple(pool_name), {:mark_bad, conn})
  end

  def parar_fertilizacao(pool_name) do
    try do
      GenServer.stop(via_tuple(pool_name))
    catch
      :exit, {:noproc, _} ->
        :ok

      :exit, reason ->
        {:error, reason}
    end
  end

  @impl true
  def init({pool_name, config}) do
    pool_size = Keyword.get(config, :pool_size, 10)

    case init_connection(config, pool_size) do
      {:ok, connections} ->
        state = %__MODULE__{
          pool_name: pool_name,
          config: config,
          pool_size: pool_size,
          available: connections,
          in_use: %{},
          waiting: :queue.new(),
          monitors: %{}
        }

        Logger.info("🌿 #{pool_name} - #{length(connections)} connections")
        {:ok, state}

      {:error, reason} ->
        Logger.error("❌ #{pool_name} - #{inspect(reason)}")
        {:error, reason}
    end
  end

  @impl true
  def handle_call({:checkout, timeout}, {pid, _ref} = from, state) do
    case state.available do
      [conn | rest] ->
        monitor_ref = Process.monitor(pid)

        new_state = %{
          state
          | available: rest,
            in_use: Map.put(state.in_use, conn, pid),
            monitors: Map.put(state.monitors, pid, {monitor_ref, conn})
        }

        {:reply, {:ok, conn}, new_state}

      [] ->
        new_waiting = :queue.in({from, timeout}, state.waiting)
        new_state = %{state | waiting: new_waiting}

        Process.send_after(self(), {:timeout, from}, timeout)

        {:noreply, new_state}
    end
  end

  @impl true
  def handle_cast({:checkin, conn}, state) do
    case Map.pop(state.in_use, conn) do
      {nil, _} ->
        Logger.warning("🌿 connection is not in use")
        {:noreply, state}

      {pid, new_in_use} ->
        {monitor_ref, _} = Map.get(state.monitors, pid, {nil, nil})

        if monitor_ref, do: Process.demonitor(monitor_ref, [:flush])

        new_monitors = Map.delete(state.monitors, pid)

        case :queue.out(state.waiting) do
          {{:value, {{waiting_pid, _ref} = from, _timeout}}, new_waiting} ->
            monitor_ref = Process.monitor(waiting_pid)

            new_state = %{
              state
              | in_use: Map.put(new_in_use, conn, waiting_pid),
                monitors: Map.put(new_monitors, waiting_pid, {monitor_ref, conn}),
                waiting: new_waiting
            }

            GenServer.reply(from, {:ok, conn})
            {:noreply, new_state}

          {:empty, _} ->
            new_state = %{
              state
              | available: [conn | state.available],
                in_use: new_in_use,
                monitors: new_monitors
            }

            {:noreply, new_state}
        end
    end
  end

  @impl true
  def handle_cast({:mark_bad, conn}, state) do
    new_state = remove_connection(state, conn)

    case new_connection(state.config) do
      {:ok, new_conn} ->
        Logger.info("🌿 Bad connection replaced")
        %{new_state | available: [new_conn | state.available]}

      {:error, reason} ->
        Logger.error("❌ Unable to create a new connection: #{inspect(reason)}")
        new_state
    end
    |> then(&{:noreply, &1})
  end

  @impl true
  def handle_info({:DOWN, monitor_ref, :process, pid, _reason}, state) do
    case Map.get(state.monitors, pid) do
      {^monitor_ref, conn} ->
        Logger.info("🌿 Client process died, releasing connection")

        new_state = %{
          state
          | available: [conn | state.available],
            in_use: Map.delete(state.in_use, conn),
            monitors: Map.delete(state.monitors, pid)
        }

        {:noreply, new_state}

      _ ->
        {:noreply, state}
    end
  end

  @impl true
  def handle_info({:timeout, from}, state) do
    GenServer.reply(from, {:error, :timeout})
    {:noreply, state}
  end

  @impl true
  def terminate(_reason, state) do
    all_connections = state.available ++ Map.keys(state.in_use)

    Enum.each(all_connections, fn conn ->
      try do
        GenServer.stop(conn)
      rescue
        _ -> :ok
      end
    end)

    Logger.info("🌿 Adubo pool stopped, connections closed")
    :ok
  end

  defp via_tuple(pool_name) do
    {:global, {:cacto_adubo, pool_name}}
  end

  defp init_connection(config, pool_size) do
    case new_connection(config) do
      {:error, reason} ->
        {:error, {:invalid_config, reason}}

      {:ok, first_conn} ->
        rest_conn =
          if pool_size > 1 do
            for _ <- 2..pool_size do
              new_connection(config)
            end
          else
            []
          end

        connections = [{:ok, first_conn} | rest_conn]

        case Enum.split_with(connections, &match?({:ok, _}, &1)) do
          {successes, []} ->
            {:ok, Enum.map(successes, fn {:ok, conn} -> conn end)}

          {_, errors} ->
            {:error, {:connections_failed, errors}}
        end
    end
  end

  defp new_connection(config) do
    config_with_sync = Keyword.put(config, :sync_connect, true)

    case Postgrex.start_link(config_with_sync) do
      {:ok, conn} ->
        case check_connection(conn) do
          :ok ->
            {:ok, conn}

          {:error, reason} ->
            {:error, reason}
        end

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp check_connection(conn) do
    try do
      query = Postgrex.prepare!(conn, "", "SELECT 1")

      case Postgrex.close(conn, query) do
        :ok -> :ok
        {:error, reason} -> {:error, reason}
      end
    rescue
      error -> {:error, error}
    catch
      :exit, reason -> {:error, {:connection_failed, reason}}
    end
  end

  defp remove_connection(state, conn) do
    %{
      state
      | available: List.delete(state.available, conn),
        in_use: Map.delete(state.in_use, conn)
    }
  end
end

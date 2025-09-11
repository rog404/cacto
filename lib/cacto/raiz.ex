defmodule Cacto.Raiz do
  defmacro __using__(opts) do
    quote do
      @pool_name unquote(opts[:adubo])
      @espinho_module unquote(infer_schema_module(__CALLER__.module))

      def get_by(clauses) when is_list(clauses) do
        Cacto.Raiz.get_by(@pool_name, @espinho_module, clauses)
      end

      def insert(%Cacto.Broto{} = broto) do
        Cacto.Raiz.insert(@pool_name, @espinho_module, broto)
      end

      def insert(params) when is_map(params) do
        broto = Cacto.Broto.cast(@espinho_module, params)
        Cacto.Raiz.insert(@pool_name, @espinho_module, broto)
      end
    end
  end

  defp infer_schema_module(repo_module) do
    module_parts = Module.split(repo_module)

    case List.last(module_parts) do
      module_name when is_binary(module_name) ->
        schema_name = String.replace_suffix(module_name, "Repo", "")

        namespace = Enum.drop(module_parts, -1)

        Module.concat(namespace ++ [schema_name])

      _ ->
        raise ArgumentError, "Cannot infer schema module from #{inspect(repo_module)}"
    end
  end

  def get_by(pool_name, espinho, clauses) when is_list(clauses) do
    source = espinho.__espinho__(:source)

    {where_clause, params} = build_where_clause(clauses)

    query = "SELECT * FROM #{source}#{where_clause}"

    Cacto.Adubo.fertilizar(pool_name, fn conn ->
      case Postgrex.query(conn, query, params) do
        {:ok, %{num_rows: 0}} ->
          nil

        {:ok, %{num_rows: 1, columns: columns, rows: [row]}} ->
          build_struct(espinho, columns, row)

        {:ok, %{num_rows: count}} when count > 1 ->
          raise "Expected at most 1 result, got #{count}"

        {:error, reason} ->
          raise "Database error: #{inspect(reason)}"
      end
    end)
  end

  defp build_where_clause([]), do: {"", []}

  defp build_where_clause(clauses) do
    {conditions, params} =
      clauses
      |> Enum.with_index(1)
      |> Enum.map(fn {{field, value}, index} ->
        {"#{field} = $#{index}", value}
      end)
      |> Enum.unzip()

    where_clause = " WHERE " <> Enum.join(conditions, " AND ")
    {where_clause, params}
  end

  def insert(pool_name, espinho, %Cacto.Broto{} = broto) do
    unless Cacto.Broto.valid?(broto) do
      {:error, broto}
    else
      changes = Cacto.Broto.changes(broto)

      if Enum.empty?(changes) do
        {:error, "No changes to insert"}
      else
        source = espinho.__espinho__(:source)

        {fields, placeholders, values} = build_insert_query_parts(changes)

        query = "INSERT INTO #{source} (#{fields}) VALUES (#{placeholders}) RETURNING *"

        Cacto.Adubo.fertilizar(pool_name, fn conn ->
          case Postgrex.query(conn, query, values) do
            {:ok, %{num_rows: 1, columns: columns, rows: [row]}} ->
              new_struct = build_struct(espinho, columns, row)
              {:ok, new_struct}

            {:error, reason} ->
              {:error, "Database error: #{inspect(reason)}"}
          end
        end)
      end
    end
  end

  defp build_insert_query_parts(changes) do
    {fields, values} = Enum.unzip(changes)

    fields_str = fields |> Enum.map(&to_string/1) |> Enum.join(", ")
    placeholders = 1..length(values) |> Enum.map(&"$#{&1}") |> Enum.join(", ")

    {fields_str, placeholders, values}
  end

  defp build_struct(espinho, columns, row) do
    data_map =
      columns
      |> Enum.zip(row)
      |> Enum.into(%{})

    attrs =
      espinho.__espinho__(:campos)
      |> Enum.map(fn field ->
        field_name = Atom.to_string(field)
        value = Map.get(data_map, field_name)
        {field, value}
      end)
      |> Enum.into(%{})

    meta = %{state: :loaded, source: espinho.__espinho__(:source)}
    attrs = Map.put(attrs, :__meta__, meta)

    struct(espinho, attrs)
  end
end

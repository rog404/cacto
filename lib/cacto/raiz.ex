defmodule Cacto.Raiz do
  defmacro __using__(opts) do
    quote do
      @adubo_name unquote(opts[:adubo])

      def get_by(espinho, clauses) when is_list(clauses) do
        Cacto.Raiz.get_by(@adubo_name, espinho, clauses)
      end
    end
  end

  def get_by(adubo_name, espinho, clauses) when is_list(clauses) do
    source = espinho.__espinho__(:source)

    {where_clause, params} = build_where_clause(clauses)

    query = "SELECT * FROM #{source}#{where_clause}"

    Cacto.Adubo.fertilizar(adubo_name, fn conn ->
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

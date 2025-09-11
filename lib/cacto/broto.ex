defmodule Cacto.Broto do
  defstruct [:data, :params, :changes, :valid?, :errors, :required]

  def cast(data_or_espinho, params) when is_map(params) do
    {espinho, data} = extract_espinho_and_data(data_or_espinho)

    params = stringify_params(params)
    
    # Automaticamente usa todos os campos do espinho
    permitted = espinho.__espinho__(:campos)

    changes =
      permitted
      |> Enum.reduce(%{}, fn campo, acc ->
        campo_str = to_string(campo)

        if Map.has_key?(params, campo_str) and not is_nil(params[campo_str]) do
          case cast_field(espinho, campo, params[campo_str]) do
            {:ok, value} -> Map.put(acc, campo, value)
            {:error, _} -> acc
          end
        else
          acc
        end
      end)

    cast_errors = validate_cast_errors(espinho, params, permitted)
    
    # Automaticamente valida campos obrigatórios definidos no schema
    campos_obrigatorios = espinho.__espinho__(:campos_obrigatorios)
    required_errors = validate_required_fields(data, changes, campos_obrigatorios)
    
    all_errors = cast_errors ++ required_errors

    %__MODULE__{
      data: data,
      params: params,
      changes: changes,
      valid?: Enum.empty?(all_errors),
      errors: all_errors,
      required: campos_obrigatorios
    }
  end


  def valid?(%__MODULE__{valid?: valid}), do: valid

  def errors(%__MODULE__{errors: errors}), do: errors

  def changes(%__MODULE__{changes: changes}), do: changes

  defp extract_espinho_and_data(module) when is_atom(module) do
    if function_exported?(module, :__espinho__, 1) do
      {module, nil}
    else
      raise ArgumentError, "#{inspect(module)} is not a valid Espinho schema"
    end
  end

  defp extract_espinho_and_data(%{__struct__: espinho} = data) do
    if function_exported?(espinho, :__espinho__, 1) do
      {espinho, data}
    else
      raise ArgumentError, "#{inspect(espinho)} is not a valid Espinho schema"
    end
  end

  defp stringify_params(params) when is_map(params) do
    Enum.into(params, %{}, fn
      {key, value} when is_atom(key) -> {to_string(key), value}
      {key, value} when is_binary(key) -> {key, value}
    end)
  end

  defp cast_field(espinho, campo, value) do
    case espinho.__espinho__(:tipo, campo) do
      nil ->
        {:error, "unknown field"}

      type ->
        cast_type(type, value)
    end
  end

  defp cast_type(:string, value) when is_binary(value), do: {:ok, value}
  defp cast_type(:string, value) when is_atom(value), do: {:ok, to_string(value)}
  defp cast_type(:string, value), do: {:ok, to_string(value)}

  defp cast_type(:integer, value) when is_integer(value), do: {:ok, value}

  defp cast_type(:integer, value) when is_binary(value) do
    case Integer.parse(value) do
      {int, ""} -> {:ok, int}
      _ -> {:error, "invalid integer"}
    end
  end

  defp cast_type(:float, value) when is_float(value), do: {:ok, value}
  defp cast_type(:float, value) when is_integer(value), do: {:ok, value * 1.0}

  defp cast_type(:float, value) when is_binary(value) do
    case Float.parse(value) do
      {float, ""} -> {:ok, float}
      _ -> {:error, "invalid float"}
    end
  end

  defp cast_type(:boolean, value) when is_boolean(value), do: {:ok, value}
  defp cast_type(:boolean, "true"), do: {:ok, true}
  defp cast_type(:boolean, "false"), do: {:ok, false}
  defp cast_type(:boolean, "1"), do: {:ok, true}
  defp cast_type(:boolean, "0"), do: {:ok, false}

  defp cast_type(:date, %Date{} = value), do: {:ok, value}

  defp cast_type(:date, value) when is_binary(value) do
    case Date.from_iso8601(value) do
      {:ok, date} -> {:ok, date}
      {:error, _} -> {:error, "invalid date"}
    end
  end

  defp cast_type(:datetime, %DateTime{} = value), do: {:ok, value}
  defp cast_type(:datetime, %NaiveDateTime{} = value), do: {:ok, value}

  defp cast_type(:datetime, value) when is_binary(value) do
    case NaiveDateTime.from_iso8601(value) do
      {:ok, datetime} -> {:ok, datetime}
      {:error, _} -> {:error, "invalid datetime"}
    end
  end

  defp cast_type(_, _), do: {:error, "invalid type"}

  defp validate_cast_errors(schema, params, permitted) do
    permitted
    |> Enum.reduce([], fn field, acc ->
      field_str = to_string(field)

      if Map.has_key?(params, field_str) do
        case cast_field(schema, field, params[field_str]) do
          {:ok, _} -> acc
          {:error, reason} -> [{field, reason} | acc]
        end
      else
        acc
      end
    end)
    |> Enum.reverse()
  end

  defp validate_required_fields(data, changes, campos_obrigatorios) do
    campos_obrigatorios
    |> Enum.reduce([], fn campo, acc ->
      cond do
        Map.has_key?(changes, campo) and not is_nil(Map.get(changes, campo)) ->
          acc

        not is_nil(data) and Map.has_key?(data, campo) and
            not is_nil(Map.get(data, campo)) ->
          acc

        true ->
          [{campo, "is required"} | acc]
      end
    end)
    |> Enum.reverse()
  end
end

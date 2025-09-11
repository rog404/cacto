defmodule Cacto.Espinho do
  defmacro __using__(_opts) do
    quote do
      import Cacto.Espinho, only: [espinho: 2, campo: 2, campo: 3]

      Module.register_attribute(__MODULE__, :cacto_espinho?, persist: true)
      Module.put_attribute(__MODULE__, :cacto_espinho?, true)
    end
  end

  defmacro espinho(source, do: block) do
    quote do
      @source unquote(source)
      @campos []
      @tipos_campos %{}
      @campos_obrigatorios []

      unquote(block)

      @campos Enum.reverse(@campos)

      defstruct @campos ++ [:__meta__]

      def __espinho__(:source), do: @source
      def __espinho__(:campos), do: @campos
      def __espinho__(:tipos_campos), do: @tipos_campos
      def __espinho__(:campos_obrigatorios), do: @campos_obrigatorios
      def __espinho__(:tipo, campo), do: Map.get(@tipos_campos, campo)
    end
  end

  defmacro campo(name, type, opts \\ []) do
    quote do
      unless unquote(type) in [:string, :integer, :float, :date, :datetime, :boolean] do
        raise ArgumentError, "invalid type: #{inspect(unquote(type))}"
      end

      @campos [unquote(name) | @campos]
      @tipos_campos Map.put(@tipos_campos, unquote(name), unquote(type))
      
      if Keyword.get(unquote(opts), :required, false) do
        @campos_obrigatorios [unquote(name) | @campos_obrigatorios]
      end
    end
  end
end

defmodule Flagpack.Presentation do
  @moduledoc false

  use Phoenix.Component

  defmacro attributes do
    quote do
      attr :id, :string, default: nil, doc: "Unique HTML ID and suffix for SVG references."
      attr :class, :string, default: nil, doc: "CSS classes for the outer element."
      attr :label, :string, default: nil, doc: "Accessible name for an informative flag."
      attr :title, :string, default: nil, doc: "SVG title and alternative accessible name."
      attr :decorative, :boolean, default: nil, doc: "Hide the SVG from assistive technology."
      attr :size, :any, default: nil, doc: "Width in pixels, or :sm, :md, :lg."
      attr :rounded, :boolean, default: false
      attr :border, :boolean, default: false
      attr :shadow, :boolean, default: false
      attr :shape, :atom, values: [:rect, :square, :circle], default: :rect
      attr :wrapper, :boolean, default: true, doc: "Set to false to render the SVG alone."
      attr :rest, :global
    end
  end

  @sizes %{sm: "1.5rem", md: "2rem", lg: "3rem"}

  def render(assigns, paths) do
    assigns = assigns |> prepare() |> assign(:paths, paths)

    image = ~H"""
    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 32 24" {@svg_attrs}>
      <title :if={@svg_title} id={@svg_title_id}><%= @svg_title %></title>
      <%= @paths %>
    </svg>
    """

    if assigns.wrapper do
      assigns = assign(assigns, :image, image)

      ~H"""
      <div {@wrapper_attrs}><%= @image %></div>
      """
    else
      image
    end
  end

  defp prepare(assigns) do
    {aria, host} =
      assigns.rest
      |> Map.new(fn {key, value} -> {to_string(key), value} end)
      |> Map.split_with(fn {key, _} -> key == "role" or String.starts_with?(key, "aria-") end)

    label = text(assigns.label) || text(aria["aria-label"])
    title = text(assigns.title)
    title_id = if title, do: "#{assigns.id}-title"
    meaningful = label || title || text(aria["aria-labelledby"])

    accessible =
      cond do
        assigns.decorative == true or aria["aria-hidden"] in [true, "true"] ->
          %{"aria-hidden" => "true", "focusable" => "false"}

        is_nil(meaningful) and assigns.decorative != false and aria["aria-hidden"] not in [false, "false"] ->
          Map.merge(aria, %{"aria-hidden" => "true", "focusable" => "false"})

        true ->
          aria
          |> Map.put_new("role", "img")
          |> Map.put("aria-label", label)
          |> Map.put_new("aria-labelledby", if(!label, do: title_id))
      end

    host = Map.merge(host, %{"id" => assigns.id, "class" => assigns.class})
    style = style(assigns, assigns.shape)
    svg = Map.put(accessible, "preserveAspectRatio", if(assigns.shape != :rect, do: "xMidYMid slice"))

    svg =
      if assigns.wrapper do
        Map.put(svg, "style", style)
      else
        Map.merge(host, svg) |> Map.put("style", join_style(style, host["style"]))
      end

    assigns
    |> assign(:wrapper_attrs, host)
    |> assign(:svg_attrs, svg)
    |> assign(:svg_title, title)
    |> assign(:svg_title_id, title_id)
  end

  defp style(assigns, shape) do
    size = size(assigns.size)
    rounded = assigns.rounded
    border = assigns.border
    shadow = assigns.shadow

    []
    |> add_size(size, shape)
    |> add_shape(shape, rounded)
    |> add_if(border, "border: 1px solid rgba(0, 0, 0, 0.16)")
    |> add_if(shadow, "box-shadow: 0 1px 3px rgba(0, 0, 0, 0.18)")
    |> add_if(border, "box-sizing: border-box")
    |> Enum.join("; ")
    |> blank()
  end

  defp add_size(styles, nil, _shape), do: styles
  defp add_size(styles, size, :rect), do: styles ++ ["width: #{size}", "height: auto"]
  defp add_size(styles, size, _shape), do: styles ++ ["width: #{size}", "height: #{size}"]

  defp add_shape(styles, :rect, rounded), do: add_radius(styles, rounded)
  defp add_shape(styles, :square, rounded), do: ["aspect-ratio: 1 / 1" | add_radius(styles, rounded)]

  defp add_shape(styles, :circle, _rounded),
    do: styles ++ ["aspect-ratio: 1 / 1", "border-radius: 50%", "clip-path: circle(50% at 50% 50%)"]

  defp add_radius(styles, true), do: styles ++ ["border-radius: 0.375rem"]
  defp add_radius(styles, false), do: styles

  defp size(value) when is_integer(value) and value > 0, do: "#{value}px"
  defp size(value) when is_atom(value), do: Map.get(@sizes, value)
  defp size(_value), do: nil

  defp text(value) when is_binary(value) do
    if String.trim(value) == "", do: nil, else: value
  end

  defp text(_value), do: nil

  defp add_if(list, true, value), do: list ++ [value]
  defp add_if(list, false, _value), do: list

  defp join_style(nil, nil), do: nil
  defp join_style(style, nil), do: style
  defp join_style(nil, style), do: style
  defp join_style(style, user), do: "#{style}; #{user}"

  defp blank(""), do: nil
  defp blank(value), do: value
end

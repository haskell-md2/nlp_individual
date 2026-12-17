defmodule TimeShift do

  @await_timeout_ms 5_000

  def shift({{y, m, d}, {h, mi, s}}, offset_minutes) do
    {:ok, dt} = NaiveDateTime.new(y, m, d, h, mi, s)
    new_dt = NaiveDateTime.add(dt, offset_minutes * 60, :second)

    {{new_dt.year, new_dt.month, new_dt.day},
     {new_dt.hour, new_dt.minute, new_dt.second}}
  end

  def run(events, offset_minutes) do
    tasks =
      Enum.map(events, fn event ->
        Task.async(fn -> {event, shift(event, offset_minutes)} end)
      end)

    results = Enum.map(tasks, &Task.await(&1, @await_timeout_ms))

    print_report(results, offset_minutes)
  end

  defp print_report(results, offset_minutes) do
    IO.puts("Смещение: +#{offset_minutes} минут")
    IO.puts(String.duplicate("=", 70))

    Enum.each(results, fn {orig, shifted} ->
      IO.puts("Исходное: #{inspect(orig)}")
      IO.puts("Новое:    #{inspect(shifted)}")
      IO.puts(String.duplicate("-", 70))
    end)

    IO.puts("Обработано событий: #{length(results)}")
  end
end

# --- Демонстрация ---

events = [
  {{2024, 12, 31}, {23, 50, 0}},   # переход через границу года
  {{2024, 12, 31}, {23, 45, 30}},  # переход через границу года
  {{2024, 2, 28}, {23, 50, 0}},    # переход через конец февраля (високосный год)
  {{2024, 2, 29}, {23, 50, 0}},    # переход в март
  {{2024, 1, 31}, {23, 30, 0}},    # переход через конец месяца
  {{2025, 3, 1}, {0, 0, 0}}        # обычное событие
]

TimeShift.run(events, 30)
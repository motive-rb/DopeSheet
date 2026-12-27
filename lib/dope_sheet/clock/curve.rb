# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Curve < Data.define(:lens, :series)
      def at(time) = series.at(lens.place(time))

      def steady? = series.steady?

      def level = series.level

      def zeros = Zeros.new(series:).to_a.map { lens.time(it) }

      def slope = with(series: series.slope.scaled(lens.rate))

      def integral = with(series: series.integral.scaled(lens.half))
    end
  end
end

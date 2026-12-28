# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Bow < Data.define(:numbers)
      # How many times farther a number has to go, all along the bow, than it strays
      # from the parabola, to be sure to go one way.
      SURE = 1_000
      private_constant :SURE

      def close? = [1, 3].all? { astray(it) <= allowed }

      def turn = parabola.turn

      private def allowed = [Crossing.leeway(middle), parabola.slowest / SURE].max

      private def astray(quarter) = (expected(quarter) - numbers.fetch(quarter)).abs

      private def expected(quarter) = parabola.at(quarter / 4.0)

      private def parabola = Parabola.through(numbers.fetch(0), middle, numbers.fetch(4))

      private def middle = numbers.fetch(2)
    end
    private_constant :Bow
  end
end

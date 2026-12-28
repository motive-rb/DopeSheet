# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Reach < Data.define(:low, :high)
      def self.of(numbers) = numbers.sort.then { new(low: it.fetch(0), high: it.fetch(-1)) }

      def covers?(number) = number.between?(low, high)

      def blurred = widened([low, high].map { Crossing.leeway(it) }.max)

      def roomy = widened(high - low)

      def counts(step) = (((low / step).ceil)..((high / step).floor))

      private def widened(room) = with(low: low - room, high: high + room)
    end
    private_constant :Reach
  end
end

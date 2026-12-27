# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Waves < Data.define(:place)
      def self.sum(heights, terms)
        # To Steep, what zip pairs up can be nil.
        heights.zip(terms).sum(0.0) { |height, term| height * term.to_f }
      end

      def first(count) = pairs.first(count).map(&:first)

      def sum(terms) = Waves.sum(first(terms.size), terms)

      # Each wave comes from the two before it, by arithmetic that gives the same
      # bits on every system, which cosines don't.
      private def pairs = Enumerator.produce([1.0, place]) { |wave, after| [after, (after * twice) - wave] }

      private def twice = 2 * place
    end
  end
end

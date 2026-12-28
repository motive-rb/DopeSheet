# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Reading < Data.define(:stretch, :since, :level)
      def self.from(point, stretch) = new(stretch:, since: point.time, level: point.number)

      def at(time) = level + stretch.gone(since, time)

      def runs = [*turns, finish].each_cons(2).map { Run.across(it, self) }

      private def turns = candidates.reduce([start]) { |turns, point| turn?(turns.last, point) ? [*turns, point] : turns }

      # Where a curve levels off, rounding can make time seem to turn back and forth
      # without getting anywhere.
      private def turn?(before, point) = [before, finish].none? { it.at?(point.number) }

      private def candidates = stretch.turns.map { point(it) }

      private def start = point(stretch.window.from)

      private def finish = point(stretch.window.to)

      private def point(time) = Point.of(self, time)
    end
    private_constant :Reading
  end
end

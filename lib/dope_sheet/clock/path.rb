# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Path < Data.define(:runs)
      def way = first.way

      def start = first.first

      def finish = last.last

      def span = Range.new(start.time, finish.time)

      def time_of(number) = crossing(number)&.time || finish.time

      def over(range) = Moment.span([at(range.begin), at(range.end)].sort)

      private def crossing(number) = runs.lazy.map { Crossing.new(run: it, number:, way:) }.find(&:reached?)

      private def at(time) = run_at(time).at(time)

      private def run_at(time) = runs.find { it.lasts?(time) } || last

      private def first = runs.fetch(0)

      private def last = runs.fetch(-1)
    end
    private_constant :Path
  end
end

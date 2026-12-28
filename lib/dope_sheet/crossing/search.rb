# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Search < Data.define(:lens, :marks, :film)
      def crossings = laps.flat_map(&:gaits).flat_map { it.crossings(marks, film) }

      def gaits(rows) = rows.select { during?(it) }.flat_map { sweep(it).gaits }

      def near?(numbers) = marks.near?(Reach.of(numbers).roomy)

      private def during?(looks) = Interval.across(looks).span.overlap?(film)

      private def sweep(looks) = Sweep.new(search: self, looks: lens.fill(looks))

      private def laps = corners.windows(film).map { Lap.new(search: self, window: it) }

      private def corners = Clock::Corners.of(lens.part, film)
    end
    private_constant :Search
  end
end

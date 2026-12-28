# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    module Gait
      def crossings(marks, film) = crossed(marks.between(reach(film))).sort_by(&:time)

      def crosses?(mark) = [start, finish].map { it.there?(mark, way) } == [false, true]

      private def crossed(marks) = marks.select { crosses?(it) }.map { crossing(it) }

      private def crossing(mark) = Crossing.new(time: time_of(mark), mark:, rising: way.positive?)

      private def way = start.way_to(finish.number)

      private def start = interval.from

      private def finish = interval.to
    end
    private_constant :Gait
  end
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    module Gait
      def crossings(marks) = crossed(marks).map { Crossing.new(time: time_of(it), mark: it, rising: way.positive?) }

      def crosses?(mark) = [start, finish].map { it.there?(mark, way) } == [false, true]

      private def crossed(marks) = marks.between(interval.reach).select { crosses?(it) }

      private def way = start.way_to(finish.number)

      private def start = interval.from

      private def finish = interval.to
    end
  end
end

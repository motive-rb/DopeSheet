# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Arrival < Trip
      def self.all(moves, timing) = moves.transform_values { it.arrival(timing) }

      def join(entry) = entry.turn(self, entry.route.via(self))

      def along(plan) = Excerpt.at(plan, finish).cut? ? leaving(finish) : way(plan).by_way_of(self)

      def by_way_of(stop) = stop.no_sooner_than(over?(stop.finish) ? finish : start)

      def no_sooner_than(time) = leaving([start, time].max)

      private def way(plan) = plan.latest(Moment.before(finish)).passage.trip
    end
    private_constant :Arrival
  end
end

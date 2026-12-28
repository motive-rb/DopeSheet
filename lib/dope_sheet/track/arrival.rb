# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Arrival < Trip
      def self.all(moves, timing) = moves.transform_values { it.arrival(timing) }

      def join(entry) = entry.turn(self, entry.route.via(self))

      def by_way_of(stop) = stop.no_sooner_than(start)

      def no_sooner_than(time) = leaving([start, time].max)
    end
    private_constant :Arrival
  end
end

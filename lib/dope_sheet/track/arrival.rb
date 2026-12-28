# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Arrival < Trip
      def self.all(moves, timing) = moves.transform_values { it.arrival(timing) }

      def join(channel) = channel.trip(finish).by_way_of(self).reduce(channel) { |longer, trip| longer.go(trip) }

      def by_way_of(stop) = [stop.on(self), *onward(stop.finish)]

      def on(way) = leaving([start, way.start].max)

      private def onward(time) = over?(time) ? [] : [leaving(time)]

      private def leaving(time) = with(timing: timing.with(start: time))
    end
    private_constant :Arrival
  end
end

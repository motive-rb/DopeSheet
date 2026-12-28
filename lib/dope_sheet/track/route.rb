# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Route < Data.define(:stops, :ways)
      def self.to(stop) = new(stops: [stop], ways: [])

      def via(stop) = beyond(stop.start).with_stop(stop)

      def toward(way) = beyond(way.start).with(ways: [way])

      def ahead = trips.fetch(0)

      def onwards(time) = ahead.over?(time) ? beyond(ahead.finish).left : []

      protected def with_stop(stop) = with(stops: [*stops, stop].sort_by(&:finish))

      protected def left = trips.empty? ? [] : [self]

      protected def trips
        sooner, later = stops.partition { sooner?(it) }
        [*sooner, *ways, *later]
      end

      private def sooner?(stop) = ways.all? { stop.over?(it.finish) }

      private def beyond(time) = with(stops: to_come(stops, time), ways: to_come(ways, time))

      private def to_come(trips, time) = trips.reject { it.over?(time) }
    end
    private_constant :Route
  end
end

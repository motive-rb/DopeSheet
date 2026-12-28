# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Passage < Data.define(:trip, :origin, :since)
      def self.opening(trip) = new(trip:, origin: Rest.new(trip.to), since: trip.start)

      def self.staying(time, number) = opening(Hold.from(time, number))

      def finish = trip.finish

      def starting?(time) = trip.starting?(time)

      def at(time) = trip.call(origin.at(time), time)

      def landed(time) = trip.over?(time) ? finish : since

      def going(time) = origin.going(time).scaled(trip.kept(time))

      def corners = [*trip.corners, *origin.corners]
    end
    private_constant :Passage
  end
end

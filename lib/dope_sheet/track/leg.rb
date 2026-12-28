# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Leg < Data.define(:trip, :nudges)
      def initialize(trip:, nudges: Nudges::NONE) = super

      def finish = trip.finish

      def corners = [trip, trip.origin, nudges].flat_map(&:corners)

      def nudged(nudge) = with(nudges: nudges.add(nudge))

      def at(time) = nudges.at(time, trip.at(time))

      def landed(time) = [trip.landed(time), *nudges.landed(time)].max

      def going(time) = trip.going(time) + nudges.going(time)

      def origin_at(time) = trip.starting?(time) ? trip.origin : given_over(time, going(time))

      private def given_over(time, going) = Leg.new(trip: Handover.of(without(going), time).trip, nudges: going)

      private def without(going) = with(nudges: nudges + going.scaled(-1.0))
    end
    private_constant :Leg
  end
end

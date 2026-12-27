# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Channel < Data.define(:trips, :nudges)
      def self.opening(trip) = new(trips: Plan.of(trip), nudges: Plan.of(Nudges.none))

      def at(time) = nudges.latest(time).at(time, trip(time).at(time))

      def trip(time) = trips.latest(time)

      def landed(time) = [trip(time).landed(time), *nudges.latest(time).landed(time)].max

      def add(trip) = trip.join(self)

      def go(trip) = with(trips: trips.add(trip))

      def nudge(added) = with(nudges: nudges.add(added))

      def before(time) = with(trips: trips.until(time), nudges: nudges.until(time))

      def stopped(time) = before(time).go(still(time)).nudge(Nudges.none(time))

      private def still(time) = trip(time).stopped(time, at(time))
    end
  end
end

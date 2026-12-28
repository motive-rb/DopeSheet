# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Entry < Data.define(:change, :leg, :route)
      def self.opening(trip) = new(change: trip, leg: Leg.opening(trip), route: Route.to(trip))

      def start = change.start

      def to_come?(time) = Moment.to_come?(start, time)

      def follows?(other) = change.follows?(other)

      def corners(till) = [start, *leg.corners.select { it.between?(start, till) }, till]

      def changes = [change]

      def nudged(nudge) = Entry.new(change: nudge, leg: leg.nudged(nudge), route:)

      def turn(change, onto) = Entry.new(change:, leg: leg_to(onto.ahead, change.start), route: onto)

      def onwards(time) = route.onwards(time).map { go_on(it) }

      private def go_on(rest) = Onward.along(rest, leg_to(rest.ahead, leg.finish))

      private def ahead = route.ahead

      # A channel that is still bound for the same place goes on as it was.
      private def leg_to(trip, time) = (trip == ahead) ? leg : trip.leaving(time).after(leg)
    end
    private_constant :Entry
  end
end

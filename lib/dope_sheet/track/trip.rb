# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Trip < Data.define(:timing, :move, :origin, :since)
      def initialize(timing:, move:, origin: Rest.new(move.to), since: timing.start) = super

      def self.all(moves, timing) = moves.transform_values { it.trip(timing) }

      def start = timing.start

      def finish = timing.finish

      def follows?(other) = Moment.to_come?(start, other.start)

      def starting?(time) = timing.starting?(time)

      def over?(time) = Moment.come?(finish, time)

      def at(time) = move.call(origin.at(time), progress(time))

      def landed(time) = over?(time) ? finish : since

      def corners = timing.corners

      def after(leg) = Leg.new(trip: with(origin: origin_after(leg), since: leg.landed(start)))

      def going(time) = origin.going(time).scaled(move.kept(progress(time)))

      def join(channel) = channel.go(self)

      def by_way_of(stop) = [stop]

      private def origin_after(leg) = leg.origin_at(start)

      private def progress(time) = timing.progress(time)
    end
    private_constant :Trip
  end
end

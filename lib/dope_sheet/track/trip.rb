# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Trip < Data.define(:timing, :move)
      def self.all(moves, timing) = moves.transform_values { it.trip(timing) }

      def start = timing.start

      def finish = timing.finish

      def follows?(other) = Moment.to_come?(start, other.start)

      def starting?(time) = timing.starting?(time)

      def over?(time) = Moment.come?(finish, time)

      def to = move.to

      def call(value, time) = move.call(value, progress(time))

      def kept(time) = move.kept(progress(time))

      def corners = timing.corners

      def after(leg) = Leg.new(passage: Passage.new(trip: self, origin: origin_after(leg), since: leg.landed(start)))

      def leaving(time) = with(timing: timing.with(start: time))

      def join(entry) = entry.turn(self, entry.route.toward(self))

      def by_way_of(stop) = stop

      private def origin_after(leg) = leg.origin_at(start)

      private def progress(time) = timing.progress(time)
    end
    private_constant :Trip
  end
end

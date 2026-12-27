# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Trip < Data.define(:timing, :move, :origin, :since)
      def initialize(timing:, move:, origin: Rest.new(move.to), since: timing.start) = super

      def self.all(moves, timing) = moves.transform_values { new(timing:, move: it) }

      def start = timing.start

      def finish = timing.finish

      def at(time) = move.call(origin.at(time), timing.progress(time))

      def landed(time) = (finish <= time) ? finish : since

      def after(trip) = with(origin: trip.origin_at(start), since: trip.landed(start))

      def origin_at(time) = timing.starting?(time) ? origin : Handover.of(self, time).origin

      def join(channel) = channel.go(self)

      def onward(_time) = []

      def stopped(time, value) = with(timing: Timing.at(time), move: move.with(to: value))
    end
  end
end

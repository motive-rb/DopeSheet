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

      def order = [start, 0]

      def starting?(time) = timing.starting?(time)

      def over?(time) = finish <= time

      def at(time) = move.call(origin.at(time), progress(time))

      def landed(time) = over?(time) ? finish : since

      def after(leg) = Leg.new(trip: with(origin: leg.origin_at(start), since: leg.landed(start)))

      def going(time) = origin.going(time).scaled(move.kept(progress(time)))

      def join(channel) = channel.go(self)

      def onward(_time) = []

      def stopped(time, value) = with(timing: Timing.at(time), move: move.with(to: value))

      private def progress(time) = timing.progress(time)
    end
  end
end

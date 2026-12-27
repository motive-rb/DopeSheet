# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Rest < Data.define(:to)
      def at(_time) = to
    end

    class Trip < Data.define(:timing, :move, :origin, :since)
      def initialize(timing:, move:, origin: Rest.new(move.to), since: timing.start) = super

      def self.all(moves, timing) = moves.transform_values { new(timing:, move: it) }

      def start = timing.start

      def finish = timing.finish

      def at(time) = move.call(origin.at(time), timing.progress(time))

      def landed(time) = (finish <= time) ? finish : since

      def after(trip) = with(origin: trip.origin_at(start), since: trip.landed(start))

      def origin_at(time) = (time == start && timing.under_way?(time)) ? origin : Rest.new(at(time))

      def onward(time) = (time < finish) ? [with(timing: timing.with(start: time))] : []

      def stopped(time) = with(timing: Timing.at(time), move: move.with(to: at(time)))
    end
  end
end

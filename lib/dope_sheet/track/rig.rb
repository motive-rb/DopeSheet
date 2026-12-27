# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Rig < Data.define(:channels, :marks)
      def initialize(channels: Channels.new({}), marks: Marks.new([])) = super

      def key(time, moves) = with(channels: channels.key(trips(moves, time)), marks: marks.add(time))

      def before(time)
        kept = channels.before(time)
        with(channels: kept, marks: marks.before(time, kept))
      end

      def stopped(time) = with(channels: channels.stopped(time), marks: marks.stopped(time))

      def at(time) = channels.at(time)

      def keys = marks.times.map { Key.new(time: it, values: at(it)) }

      def begun?(time) = marks.begun?(time)

      def start = marks.start

      def finish = [start, arrived(Float::INFINITY)].max

      private def trips(moves, time) = Trip.all(moves, Timing.new(start: arrived(time), finish: time))

      private def arrived(time) = [marks.latest(time), *channels.landed(time)].max
    end
  end
end

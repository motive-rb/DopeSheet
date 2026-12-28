# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Rig < Data.define(:channels, :marks)
      BLANK = new(channels: Channels.new({}), marks: Marks::NONE)

      def by(time) = marks.begun?(time) ? self : Nowhere.new(rig: self, time:)

      def key(time, moves) = arrive(moves, Pause.unless(moves, start: arrived(time), finish: time))

      def add(trips) = with(channels: channels.add(trips))

      def before(time) = with(channels: channels.before(time), marks: marks.before(time))

      def stopped(time) = with(channels: channels.stopped(time), marks: marks.stopped(time))

      def at(time) = channels.at(time)

      def start = marks.start

      def finish = [start, arrived(Float::INFINITY)].max

      private def arrive(moves, timing) = with(channels: channels.key(Arrival.all(moves, timing)), marks: marks.add(timing))

      private def arrived(time) = [marks.before_key(time), *channels.landed(Moment.before(time))].max
    end
    private_constant :Rig
  end
end

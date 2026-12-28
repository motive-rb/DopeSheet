# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Corners < Data.define(:times)
      # A part of DopeSheet's is past a corner from a microsecond before it, so the
      # clock looks at what's before the corner no later than a hair before that.
      EARLY = 1.001 * Moment::GRAIN

      # Longer than any film. Twice as long is still a Float.
      FOREVER = Float::MAX / 4

      # Corners this near each other are one. A view of what comes before a corner looks
      # a few microseconds back, and mustn't look past another corner.
      APART = 4 * Moment::GRAIN

      # How often to look at a part that can't say when its corners are.
      TICK = 0.25
      private_constant :EARLY, :FOREVER, :APART, :TICK

      def self.of(part) = case part
        when Cornered then at(part.corners.select(&:finite?))
        else Ticks.new(length: TICK)
      end

      def self.at(times) = new(times: [-FOREVER, *apart([0.0, *times].sort), FOREVER])

      private_class_method def self.apart(times) = times.slice_when { |before, after| after - before > APART }.map { it.fetch(0) }

      def index(time) = (times.bsearch_index { it > time } || last).clamp(1, last)

      def window(index) = Window.new(from: times.fetch(index - 1), to: times.fetch(index), early: EARLY)

      def back_from(number) = (number - 1).downto(index(-FOREVER))

      def on_from(number) = (number + 1).upto(last)

      private def last = times.size - 1
    end
  end
end

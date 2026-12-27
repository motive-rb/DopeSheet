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

      # How often to look at a part that can't say when its corners are.
      TICK = 0.25
      private_constant :EARLY, :FOREVER, :TICK

      def self.of(part) = case part
        when Cornered then at(part.corners.select(&:finite?))
        else Ticks.new(length: TICK)
      end

      def self.at(times) = new(times: [-FOREVER, *[0.0, *times].uniq.sort, FOREVER])

      def index(time) = next_after(time).clamp(1, last)

      def window(index) = Window.new(from: times.fetch(index - 1), to: times.fetch(index), early: EARLY)

      def back_from(number) = (number - 1).downto(index(times.fetch(0)))

      def on_from(number) = (number + 1).upto(last)

      private def next_after(time) = times.bsearch_index { it > time } || last

      private def last = times.size - 1
    end
  end
end

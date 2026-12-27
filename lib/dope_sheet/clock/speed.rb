# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Speed
      def self.stretch(look) = look.curve.then { |pace| Stretch.of(look.window, pace, pace.integral) }

      def initialize(part)
        @reel = Reel.new(part, Speed)
        @start = @reel.index(0.0)
        @levels = [0.0]
      end

      def elapsed(from, to) = @reel.elapsed(from, to)

      def at(time) = time.negative? ? elapsed(0.0, time) : counted(@reel.index(time) - @start, time)

      private def counted(corner, time) = level(corner) + elapsed(window(corner).from, time)

      private def level(corner)
        Range.new(@levels.size, corner).each { count_on(it) }
        @levels.fetch(corner)
      end

      private def count_on(corner) = @levels << (@levels.last + length(corner - 1))

      private def length(corner) = window(corner).then { elapsed(it.from, it.to) }

      private def window(corner) = @reel.window(@start + corner)
    end
  end
end

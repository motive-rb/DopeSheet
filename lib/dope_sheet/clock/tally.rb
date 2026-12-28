# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Tally
      def initialize(reel)
        @reel = reel
        @start = reel.index(0.0)
        @levels = [0.0]
      end

      def at(time) = counted(@reel.index(time) - @start, time)

      private def counted(corner, time) = level(corner) + @reel.elapsed(window(corner).from, time)

      private def level(corner)
        Range.new(@levels.size, corner).each { count_on(it) }
        @levels.fetch(corner)
      end

      private def count_on(corner) = @levels << (@levels.last + length(corner - 1))

      private def length(corner) = window(corner).then { @reel.elapsed(it.from, it.to) }

      private def window(corner) = @reel.window(@start + corner)
    end
    private_constant :Tally
  end
end

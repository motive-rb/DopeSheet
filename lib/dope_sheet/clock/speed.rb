# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Speed
      attr_reader :reel

      def self.part(speed) = case speed
        when Float, Integer, Rational then Dial.steady(speed.to_f)
        else speed
      end

      def initialize(speed)
        @reel = Reel.new(Speed.part(speed), Pace)
        @tally = Tally.new(@reel)
        @levels = {}
      end

      def at(time) = time.negative? ? reel.elapsed(0.0, time) : counted(time)

      def anchor(window) = Point.of(self, window.nearest(0.0))

      private def counted(time) = reel.arc(time).then { level(it) + it.so_far(time) }

      private def level(arc) = remembered(arc.start)

      private def remembered(time) = @levels[time] ||= @tally.at(time)
    end
    private_constant :Speed
  end
end

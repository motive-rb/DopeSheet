# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Hand
      def self.stretch(look) = look.curve.then { |travel| Stretch.of(look.window, travel.slope, travel) }

      def initialize(part)
        @part = part
        @reel = Reel.new(part, Hand)
      end

      def elapsed(from, to) = @reel.elapsed(from, to)

      def at(time) = @part.at(time)
    end
  end
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Hand
      attr_reader :reel

      def self.stretches(view) = Sketch.of(view.part, view.window).looks.map { stretch(it) }

      def self.stretch(look) = look.curve.then { |travel| Stretch.of(look.window, travel.slope, travel) }

      def initialize(part)
        @part = part
        @reel = Reel.new(part, Hand)
      end

      def at(time) = @part.at(time)

      def anchor(window) = Point.of(self, window.lens.middle)
    end
  end
end

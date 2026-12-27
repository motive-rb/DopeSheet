# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Stretch < Data.define(:window, :travel)
      def self.of(window, pace, travel) = pace.steady? ? Steady.new(window:, rate: pace.level) : new(window:, travel:)

      def turns = travel.slope.zeros

      def gone(from, to) = traveled(to) - traveled(from)

      private def traveled(time) = travel.at(window.nearest(time))
    end

    class Steady < Data.define(:window, :rate)
      def turns = []

      def gone(from, to) = rate * window.shared(from, to)
    end
  end
end

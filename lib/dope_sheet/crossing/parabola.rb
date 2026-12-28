# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Parabola < Data.define(:start, :setting_off, :arriving)
      def self.through(start, middle, finish) = climbing(start, middle - start, finish - middle)

      private_class_method def self.climbing(start, first, second) = new(start:, setting_off: (3 * first) - second, arriving: (3 * second) - first)

      def at(share) = start + (share * average(share))

      def turn = (setting_off / (setting_off - arriving) if turns?)

      def slowest = turns? ? 0.0 : [setting_off, arriving].map(&:abs).min

      # How fast it goes on average, over some of the way from the start.
      private def average(share) = setting_off + (share * gain / 2)

      private def gain = arriving - setting_off

      private def turns? = (setting_off * arriving).negative?
    end
    private_constant :Parabola
  end
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Point < Data.define(:time, :number)
      # Two of a scene's times that are closer than this differ only by rounding.
      HAIR = 1e-10
      private_constant :HAIR

      def self.of(part, time) = part.at(time).then { |number| number?(number) && new(time:, number: number.to_f) }

      def self.halfway(points) = points.sum(0.0, &:time) / points.size

      def self.travel(points) = points.each_cons(2).sum(0.0) { it.fetch(0).rise(it.fetch(-1)) }

      private_class_method def self.number?(answer) = answer.is_a?(Numeric) || raise(TypeError, "expected a part that answers a number, and this one answers #{answer.inspect}")

      def at?(number) = (self.number - number).abs <= HAIR

      def way_to(number) = at?(number) ? 0 : side(number)

      def to(other) = other.number - number

      def rise(other) = to(other).abs

      private def side(number) = (number > self.number) ? 1 : -1
    end
  end

  # Finding crossings looks at a part as a clock does.
  Point = Clock::Point
  private_constant :Point

  class Clock
    private_constant :Point
  end
end

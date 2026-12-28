# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Arc < Data.define(:view, :first, :middle, :last)
      include Bounded

      # How many seconds later to look, to see which way time goes.
      LATER = 1e-8
      private_constant :LATER

      def self.across(ends, view) = new(view:, first: ends.fetch(0), middle: Point.of(view, Point.halfway(ends)), last: ends.fetch(-1))

      def halves = looks.each_cons(2).map { self.class.across(it, view) }

      def legs = view.legs(looks)

      def turns = Turns.new(arc: self).to_a

      def gone(from, to) = window.shared(from, to).zero? ? 0.0 : reach(to) - reach(from)

      def lasts?(time) = last.time > time

      def start = near.time

      def so_far(time) = gone(start, time)

      def bend = middle.number - level

      def jump? = false

      def short? = length <= Moment::GRAIN

      private def looks = [first, middle, last]
    end
    private_constant :Arc
  end
end

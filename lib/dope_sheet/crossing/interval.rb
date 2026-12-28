# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Interval < Data.define(:from, :to)
      def self.all(looks) = looks.each_cons(2).map { across(it) }

      def self.across(looks) = new(from: looks.fetch(0), to: looks.fetch(-1))

      def time(share) = from.time + (length * share)

      def span = Range.new(from.time, to.time)

      def nearest(time) = time.clamp(span)

      def length = to.time - from.time

      def reach = Reach.of([from.number, to.number])

      def rise = (to.number - from.number).abs
    end
    private_constant :Interval
  end
end

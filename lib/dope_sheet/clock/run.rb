# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Run < Data.define(:reading, :first, :last)
      def self.across(points, reading) = new(reading:, first: points.fetch(0), last: points.fetch(-1))

      def way = first.way_to(last.number)

      def goes_on_in?(other) = way == other.way

      def cuts_to?(other) = last.rise(other.first) > Moment::GRAIN

      def lasts?(time) = time <= last.time

      def at(time) = reading.at(time.clamp(span))

      def end_at(number) = [first, last].find { it.at?(number) }

      def span = Range.new(first.time, last.time)
    end
    private_constant :Run
  end
end

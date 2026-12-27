# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Nudges < Data.define(:start, :nudges)
      def self.none(start = -Float::INFINITY) = new(start:, nudges: [])

      def self.of(nudge) = new(start: nudge.start, nudges: [nudge])

      def at(time, value) = nudges.reduce(value) { |number, nudge| number + nudge.at(time) }

      def landed(time) = nudges.map { it.landed(time) }

      def after(earlier) = nudges.empty? ? self : with(nudges: [*earlier.left(start), nudges.fetch(-1)])

      def left(time)
        over, going = nudges.partition { it.finish <= time }
        over.empty? ? going : [Nudge.sum(over), *going]
      end
    end
  end
end

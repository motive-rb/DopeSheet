# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Nudges < Data.define(:nudges)
      NONE = new([])

      def at(time, value) = nudges.reduce(value) { |number, nudge| number + nudge.at(time) }

      def landed(time) = nudges.map { it.landed(time) }

      def corners = nudges.flat_map(&:corners)

      def +(other) = with(nudges: nudges + other.nudges)

      def scaled(share) = with(nudges: nudges.map { it.scaled(share) })

      def going(time) = with(nudges: nudges.reject { it.over?(time) })

      def add(nudge) = with(nudges: [*left(nudge.start), nudge])

      private def left(time)
        over, going = nudges.partition { it.over?(time) }
        over.empty? ? going : [Nudge.sum(over), *going]
      end
    end
    private_constant :Nudges
  end
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Pace < Arc
      def seconds(number) = number * length

      def way_at(time) = view.at(time + LATER) <=> 0

      private def reach(time) = later(time).then { it * average(share(it)) }

      private def later(time) = window.nearest(time) - near.time

      private def share(later) = later.abs / length

      # How high the parabola is on average, over some of the way from the near end: its
      # integral, divided by how far that is.
      private def average(share) = near.number + (share * climb(share))

      private def climb(share) = steepness - (share * bend / 0.75)

      private def steepness = near.to(middle) + bend
    end
    private_constant :Pace
  end
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Way < Data.define(:lens, :interval, :turn)
      def walks = Interval.all(stops).map { Walk.new(lens:, interval: it) }

      private def stops = [interval.from, *peak, interval.to]

      # Where a curve levels off, the parabola can seem to turn when the number doesn't.
      private def peak = turns.reject { interval.reach.covers?(it.number) }

      private def turns = [turn].compact.map { corner(it) }

      private def corner(share) = lens.corner(interval.time(share))
    end
    private_constant :Way
  end
end

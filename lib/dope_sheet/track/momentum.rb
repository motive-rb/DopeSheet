# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Momentum < Data.define(:from, :speed, :reach)
      def spent(time) = (speed * reach).positive? ? coast(time) : Passage.staying(time, from)

      # Going on along the old move instead would stop the channel dead where that
      # one ends, and spending the speed over the whole of the next move would
      # carry it past anywhere it was going.
      private def coast(time) = Passage.new(trip: Trip.new(timing: braking(time), move:), origin: Rest.new(from), since: time.to_f)

      # :out_quad brakes evenly to a stop, from twice its average speed.
      private def move = Move.new(to: from + reach, ease: :out_quad)

      private def braking(time) = Timing.over(time, 2 * reach / speed)
    end
    private_constant :Momentum
  end
end

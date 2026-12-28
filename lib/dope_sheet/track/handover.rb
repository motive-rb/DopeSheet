# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Handover < Data.define(:leg, :time, :here)
      # A curve can be any lambda, so the speed is measured, over the
      # microsecond that DopeSheet's times are exact to, on each side.
      GRAINS = [Moment::GRAIN, -Moment::GRAIN].freeze

      # Shares of the time that the trip had left, at which to look for how far
      # it would have gone. They're close together at first, for a channel that
      # would have turned back soon.
      GLIMPSES = (0..12).map { 0.5 ** it }
      private_constant :GRAINS, :GLIMPSES

      def self.of(leg, time) = new(leg:, time: time.to_f, here: leg.at(time))

      def passage = momentum(speed).spent(time)

      private def momentum(speed) = Momentum.new(from: here, speed:, reach: farthest(speed))

      # The speeds on each side differ where a curve jumps or a trip ends, and
      # there the channel is as still as the slower one.
      private def speed = speeds.sort_by(&:abs).fetch(0)

      private def speeds = GRAINS.map { distance(it) / it }

      private def farthest(speed) = distances.sort_by { it * speed }.fetch(-1)

      private def distances = GLIMPSES.map { distance(it * left) }

      private def distance(seconds) = leg.at(time + seconds) - here

      private def left = leg.finish - time
    end
    private_constant :Handover
  end
end

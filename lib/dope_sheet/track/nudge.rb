# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Nudge < Trip
      def self.all(moves, timing)
        cuts = moves.select { |_, move| move.is_a?(Cut) }
        raise ArgumentError, "can't move #{cuts.keys} by an amount, since the track's steps cut from one number to the next" if cuts.any?

        super
      end

      def self.sum(nudges) = new(timing: Timing.latest(nudges), move: Move.new(to: nudges.sum(&:to)))

      def to = move.to

      def initialize(timing:, move:, origin: Rest.new(0.0), since: -Float::INFINITY) = super

      def join(channel) = channel.nudge(Nudges.of(self))
    end
  end
end

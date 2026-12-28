# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Nudge < Trip
      def self.all(moves, timing)
        cuts = moves.select { |_, move| move.is_a?(Cut) }
        raise ArgumentError, "can't move #{cuts.keys} by an amount, since the track's steps hold a value until it changes" if cuts.any?

        moves.transform_values { new(timing:, move: it) }
      end

      def self.sum(nudges) = new(timing: latest(nudges), move: Move.new(to: nudges.sum(&:to)))

      private_class_method def self.latest(nudges) = Timing.at(nudges.map(&:finish).max)

      def at(time) = call(0.0, time)

      def landed(time) = over?(time) ? finish : -Float::INFINITY

      def follows?(other) = Moment.come?(other.start, start)

      def join(entry) = entry.nudged(self)

      def scaled(share) = with(move: move.scaled(share))
    end
    private_constant :Nudge
  end
end

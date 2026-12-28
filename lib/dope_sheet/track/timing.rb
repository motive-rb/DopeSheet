# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Timing < Data.define(:start, :finish)
      def self.at(time) = new(start: time, finish: time)

      def self.over(start, length) = length.negative? ? raise(ArgumentError, "a move can't take #{length} seconds") : new(start:, finish: start + length)

      def self.latest(trips) = at(trips.map(&:finish).max)

      def corners = [start, (start + finish) / 2, finish]

      def precedes?(other) = Moment.to_come?(other.finish, finish)

      def leads_to?(time) = Moment.to_come?(time, finish)

      def cut? = over?(start)

      def over?(time) = Moment.come?(finish, time)

      def starting?(time) = Moment.come?(time, start) && under_way?(time)

      def progress(time) = under_way?(time) ? share(time) : 1.0

      private def under_way?(time) = Moment.to_come?(finish, time) && start.finite?

      private def share(time) = (time - start).fdiv(finish - start)
    end
  end

  # A dial's turns are timed as a track's moves are.
  Timing = Track::Timing
  private_constant :Timing

  class Track
    private_constant :Timing
  end
end

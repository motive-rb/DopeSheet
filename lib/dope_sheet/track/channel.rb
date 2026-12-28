# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Channel < Data.define(:plan)
      include Cornered

      def self.opening(trip) = new(plan: Plan.of(trip))

      def self.steady(number) = opening(Hold.from(-Float::INFINITY, number))

      def at(time) = plan.latest(time).at(time)

      def trip(time) = plan.latest(time).trip

      def landed(time) = plan.latest(time).landed(time)

      def corners(film = Moment.around(nil..)) = Excerpt.of(plan, film).corners

      def add(trip) = trip.join(self)

      def move(move, timing) = add(Trip.new(timing:, move:))

      def go(trip) = with(plan: plan.add(trip))

      def before(time) = with(plan: plan.until(time))

      def stopped(time) = with(plan: plan.cut(Hold.from(time, at(time))))
    end
  end

  # A dial is a channel of a track on its own.
  Channel = Track::Channel
  private_constant :Channel

  class Track
    private_constant :Channel
  end
end

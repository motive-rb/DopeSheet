# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Channel < Data.define(:plan)
      def self.opening(trip) = new(plan: Plan.of(trip))

      def self.steady(number) = opening(Trip.new(timing: Timing.at(-Float::INFINITY), move: Move.new(to: number)))

      def at(time) = plan.latest(time).at(time)

      def trip(time) = plan.latest(time).trip

      def landed(time) = plan.latest(time).landed(time)

      def add(trip) = trip.join(self)

      def move(move, timing) = add(Trip.new(timing:, move:))

      def go(trip) = with(plan: plan.add(trip))

      def before(time) = with(plan: plan.until(time))

      def stopped(time) = with(plan: plan.cut(trip(time).stopped(time, at(time))))
    end
  end
end

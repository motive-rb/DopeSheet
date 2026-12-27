# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Channel < Data.define(:trips)
      def self.opening(trip) = new(trips: Plan.new(items: [trip]))

      def at(time) = trips.latest(time).at(time)

      def add(trip) = with(trips: trips.by_way_of(trip))

      def before(time) = with(trips: trips.until(time))

      def stopped(time) = with(trips: trips.stopped(time))

      def landed(time) = trips.latest(time).landed(time)

      def finish = landed(Float::INFINITY)
    end
  end
end

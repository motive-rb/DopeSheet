# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Channels < Data.define(:named)
      def [](name) = named.fetch(name) { raise KeyError, "no channel #{name.inspect} among #{named.keys}" }

      def at(time) = named.transform_values { it.at(time) }

      def key(trips) = named.empty? ? with(named: trips.transform_values { Channel.opening(it) }) : add(trips)

      def add(trips) = with(named: named.merge(trips.to_h { |name, trip| [name, self[name].add(trip)] }))

      def before(time) = every { it.before(time) }

      def stopped(time) = every { it.stopped(time) }

      def landed(time) = named.each_value.map { it.landed(time) }

      private def every(&) = with(named: named.transform_values(&))
    end
    private_constant :Channels
  end
end

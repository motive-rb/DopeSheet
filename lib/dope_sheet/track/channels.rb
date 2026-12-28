# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Channels < Data.define(:named)
      def [](name) = named.fetch(name) { raise KeyError, "no channel #{name.inspect} among #{named.keys}" }

      def at(time) = named.transform_values { it.at(time) }

      def key(trips) = named.empty? ? with(named: trips.transform_values { Channel.opening(it) }) : change(trips) { |channel, trip| channel.key(trip) }

      def add(trips) = change(trips) { |channel, trip| channel.add(trip) }

      def before(time) = every { it.before(time) }

      def stopped(time) = every { it.stopped(time) }

      def landed(time) = named.each_value.map { it.landed(time) }

      private def change(trips, &) = with(named: named.merge(changed(trips, &)))

      private def changed(trips) = trips.to_h { |name, trip| [name, yield(self[name], trip)] }

      private def every(&) = with(named: named.transform_values(&))
    end
    private_constant :Channels
  end
end

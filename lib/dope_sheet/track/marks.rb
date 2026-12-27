# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Marks < Data.define(:times)
      def add(time) = with(times: times.dup.insert(count(time), time))

      def before(time, channels) = with(times: times.select { it <= time || channels.arrive?(it) })

      def stopped(time) = with(times: [*times.take_while { it < time }, time])

      def start = times.fetch(0, 0.0)

      def begun?(time) = times.any? && start <= time

      def latest(time) = times.first(count(time)).last || -Float::INFINITY

      private def count(time) = times.bsearch_index { it > time } || times.size
    end
  end
end

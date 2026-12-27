# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Marks < Data.define(:timings)
      NONE = new([Timing.at(-Float::INFINITY)])

      def add(timing) = with(timings: timings.dup.insert(count(timing.finish), timing))

      def before(time) = with(timings: timings.select { it.start <= time })

      def stopped(time) = with(timings: [*timings.take_while { it.finish < time }, Timing.at(time)])

      def times = timings.drop(1).map(&:finish)

      def start = timings[1]&.finish || 0.0

      def latest(time) = timings.fetch(count(time) - 1).finish

      private def count(time) = timings.bsearch_index { it.finish > time } || timings.size
    end
  end
end

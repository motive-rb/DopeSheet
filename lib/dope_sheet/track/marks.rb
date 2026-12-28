# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Marks < Data.define(:timings)
      NONE = new([Timing.at(-Float::INFINITY)])

      def add(timing)
        later, sooner = timings.partition { timing.precedes?(it) }
        with(timings: [*sooner, timing, *later])
      end

      def before(time) = with(timings: timings.select { Moment.come?(it.start, time) })

      def stopped(time) = with(timings: [*timings.take_while { Moment.to_come?(time, it.finish) }, Pause.at(time)])

      def times = timings.drop(1).map(&:finish)

      def start = timings[1]&.finish || 0.0

      def begun?(time) = timings.first(2).drop(1).any? { it.over?(time) }

      def before_key(time) = timings.fetch(place(time) - 1).finish

      # When a key can leave from all of them, the one before the first is the last.
      private def place(time) = timings.bsearch_index { !it.leads_to?(time) } || 0
    end
    private_constant :Marks
  end
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Plan < Data.define(:items)
      def latest(time) = items.fetch(started(time) - 1)

      def until(time) = with(items: items.first(started(time)))

      def add(item)
        start = item.start
        after(start).reduce(self.until(start).append(item)) { |plan, later| plan.append(later) }
      end

      def by_way_of(item)
        arrival = item.finish
        [item, *latest(arrival).onward(arrival)].reduce(self) { |plan, leg| plan.add(leg) }
      end

      def stopped(time) = self.until(time).append(latest(time).stopped(time))

      protected def append(item) = with(items: [*items, item.after(items.fetch(-1))])

      private def after(time) = items.drop(started(time))

      private def started(time) = items.bsearch_index { it.start > time } || items.size
    end
  end
end

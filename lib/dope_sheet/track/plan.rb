# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Plan < Data.define(:entries)
      def self.of(trip) = new(entries: [Entry.opening(trip)])

      def latest(time) = entries.fetch(started(time) - 1).leg

      def until(time) = first(started(time))

      def add(change) = entries.drop(place(change)).reduce(cut(change)) { |plan, later| plan.append(later.change) }

      def cut(change) = first(place(change)).append(change)

      def started(time) = count { it.to_come?(time) }

      protected def append(change) = with(entries: [*entries, entries.fetch(-1).followed_by(change)])

      private def first(count) = with(entries: entries.first(count))

      private def place(change) = count { it.follows?(change) }

      private def count(&later) = entries.bsearch_index(&later) || entries.size
    end
    private_constant :Plan
  end
end

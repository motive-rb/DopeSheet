# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Plan < Data.define(:entries)
      def self.of(trip) = new(entries: [Entry.opening(trip)])

      def latest(time) = entries.fetch(started(time) - 1).leg

      def until(time) = rewritten(started(time), [])

      def add(change) = place(change).then { rewritten(it, [change, *changes_from(it)]) }

      def cut(change) = rewritten(place(change), [change])

      def started(time) = count { it.to_come?(time) }

      private def rewritten(count, changes) = with(entries: draft(count).write(changes).entries)

      private def draft(count) = Draft.new(entries.first(count))

      private def changes_from(index) = entries.drop(index).flat_map(&:changes)

      private def place(change) = count { it.follows?(change) }

      private def count(&later) = entries.bsearch_index(&later) || entries.size
    end
    private_constant :Plan
  end
end

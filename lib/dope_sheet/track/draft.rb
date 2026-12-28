# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Draft < Data.define(:entries)
      def write(changes) = changes.reduce(self) { |draft, change| draft.by(change.start).then_on(change) }.by(Float::INFINITY)

      protected def by(time) = last.onwards(time).reduce(self) { |draft, entry| draft.add(entry).by(time) }

      protected def then_on(change) = add(change.join(last))

      protected def add(entry) = with(entries: [*entries, entry])

      private def last = entries.fetch(-1)
    end
    private_constant :Draft
  end
end

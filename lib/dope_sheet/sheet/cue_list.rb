# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class CueList < Data.define(:row, :by_name)
      def self.of(cues) = case cues
        when Array then gather(cues)
        else cues
      end

      def self.gather(cues) = Row.gather(cues).then { new(row: it, by_name: it.by_name) }

      NONE = gather([])

      def cues = row.cues

      def cues_in(range) = row.cues_in(range)

      def rows(name) = [*by_name[name]]

      def row_of(name) = by_name.fetch(name, NONE.row)

      def add(cue) = with(row: row.add(cue), by_name: by_name.merge(filed(cue)))

      def on(clock) = cues.empty? ? self : clock.play(self)

      private def filed(cue) = cue.name.then { |name| { name => row_of(name).add(cue) } }
    end
    private_constant :CueList
  end
end

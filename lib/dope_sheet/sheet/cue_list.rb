# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class CueList < Data.define(:cues)
      NONE = new(cues: [])

      def self.of(cues) = cues.is_a?(Array) ? new(cues:) : cues

      def self.gather(cues) = new(cues: cues.each_with_object([]) { |cue, row| place(cue, row) })

      def self.place(cue, row) = row.insert(row.bsearch_index { Moment.to_come?(it.time, cue.time) } || row.size, cue)

      def add(cue) = with(cues: CueList.place(cue, cues.dup))

      def cues_in(range) = cues.select { Moment.in?(it.time, range) }

      def on(clock) = Rerun.new(scene: self, clock:)
    end
  end
end

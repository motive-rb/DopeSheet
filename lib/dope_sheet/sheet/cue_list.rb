# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class CueList < Data.define(:cues)
      NONE = new(cues: [])

      def self.of(cues) = cues.is_a?(Array) ? new(cues:) : cues

      def self.gather(cues) = cues.reduce(NONE) { |list, cue| list.add(cue) }

      def add(cue) = with(cues: cues.dup.insert(place(cue.time), cue))

      def cues_in(range) = cues.select { Moment.in?(it.time, range) }

      def on(clock) = Rerun.new(scene: self, clock:, added: NONE)

      private def place(time) = cues.bsearch_index { Moment.to_come?(it.time, time) } || cues.size
    end
  end
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class Rerun < Data.define(:scene, :clock, :added)
      def cues = cues_in(nil..)

      def cues_in(range) = CueList.gather([*played(range), *added.cues_in(range)]).cues

      def add(cue) = with(added: added.add(cue))

      def on(clock) = Rerun.new(scene: self, clock:, added: CueList::NONE)

      private def played(range) = passed(range).select { Moment.in?(it.time, range) }

      private def passed(range) = clock.passes(range).flat_map { it.cues(scene, range) }
    end
  end
end

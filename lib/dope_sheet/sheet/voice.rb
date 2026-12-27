# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    module Voice
      def cues = cues_in(nil..)

      def add(cue) = Mix.new(scenes: [self], own: CueList::NONE.add(cue))

      def on(clock) = Rerun.new(scene: self, clock:)
    end
  end
end

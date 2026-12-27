# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    module Voice
      def self.of(part) = case part
        when Sheet, Clocked then part.heard
        when Part then Guest.of(part)
        else CueList::NONE
      end

      def cues = cues_in(nil..)

      def cues_in(range) = CueList.gather(given(range)).cues_in(range)

      def add(cue) = Mix.new(scenes: [self], own: CueList::NONE.add(cue))

      def on(clock) = clock.play(self)
    end
  end
end

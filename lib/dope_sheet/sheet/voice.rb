# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    module Voice
      def self.of(part) = case part
        when Sheet, Clocked then part.heard
        else Guest.of(part)
      end

      def cues = cues_in(nil..)

      def cues_in(range) = Row.gather(given(range)).cues_in(range)

      def add(cue) = Mix.new(scenes: [self], own: CueList::NONE.add(cue))

      def on(clock) = clock.play(self)
    end
  end

  # A part on a clock gives its cues as a sheet gives those of a part.
  Voice = Sheet::Voice
  private_constant :Voice

  class Sheet
    private_constant :Voice
  end
end

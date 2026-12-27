# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class Mix < Data.define(:scenes, :own)
      include Voice

      def self.of(voices, own) = voices.reject { CueList::NONE.equal?(it) }.then { |scenes| scenes.empty? ? own : new(scenes:, own:) }

      def given(range) = [*scenes, own].flat_map { it.cues_in(range) }

      def add(cue) = with(own: own.add(cue))
    end
  end
end

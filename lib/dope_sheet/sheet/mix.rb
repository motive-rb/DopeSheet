# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class Mix < Data.define(:scenes, :own)
      include Voice

      def self.of(voices, own) = voices.reject { CueList::NONE.equal?(it) }.then { |scenes| scenes.empty? ? own : new(scenes:, own:) }

      def given(range) = voices.flat_map { it.cues_in(range) }

      def rows(name) = voices.flat_map { it.rows(name) }

      def add(cue) = with(own: own.add(cue))

      private def voices = [*scenes, own]
    end
    private_constant :Mix
  end
end

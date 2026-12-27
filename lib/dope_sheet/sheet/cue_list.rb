# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class CueList < Data.define(:cues)
      def self.of(cues) = cues.is_a?(CueList) ? cues : new(cues:)

      def add(cue)
        earlier, later = cues.partition { Moment.come?(it.time, cue.time) }
        with(cues: [*earlier, cue, *later])
      end

      def cues_in(range) = cues.select { Moment.in?(it.time, range) }
    end
  end
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class Mix < Data.define(:scenes, :own)
      include Voice

      def cues_in(range) = CueList.gather([*scenes, own].flat_map { it.cues_in(range) }).cues

      def add(cue) = with(own: own.add(cue))
    end
  end
end

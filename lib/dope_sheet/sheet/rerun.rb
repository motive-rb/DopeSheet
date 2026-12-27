# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class Rerun < Data.define(:scene, :clock)
      include Voice

      def cues_in(range) = CueList.gather(played(range).select { Moment.in?(it.time, range) }).cues

      private def played(range) = clock.passes(range).flat_map { it.cues(scene, range) }
    end
  end
end

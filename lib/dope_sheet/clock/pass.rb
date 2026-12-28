# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Pass < Data.define(:path, :reach)
      def self.along(path, slack) = new(path:, reach: Reach.of(path, slack))

      def during?(range) = path.span.overlap?(range)

      def cues(list, range) = passed(list, range).map { replay(it) }

      private def replay(cue) = cue.replayed(path.time_of(cue.time), path.way)

      private def passed(list, range) = list.cues_in(scene(range)).select { reach.takes?(it.time) }

      private def scene(range) = Moment.around(path.over(Moment.around(range)))
    end
    private_constant :Pass
  end
end

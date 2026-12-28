# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Take < Data.define(:paths)
      def self.of(runs) = new(paths: runs.chunk_while { |before, after| before.goes_on_in?(after) }.map { Path.new(runs: it) })

      def rolling = with(paths: paths.drop_while { it.way.zero? })

      def passes = [*landing, *moving.map { Pass.along(it, slack(it)) }]

      private def landing = paths.first(1).map { Landing.at(it.start, it.way) }

      private def moving = paths.reject { it.way.zero? }

      # A clock that turns back at a cue, or stops there, has reached it. One that's
      # cut away hasn't.
      private def slack(path) = path.equal?(paths.last) ? -Moment::GRAIN : Moment::GRAIN
    end
    private_constant :Take
  end
end

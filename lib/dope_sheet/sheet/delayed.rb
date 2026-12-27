# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class Delayed < Data.define(:scene, :start)
      include Voice

      def given(range) = due(range).map { it.later(start.time) }

      private def due(range) = scene.cues_in(start.before(range))
    end
  end
end

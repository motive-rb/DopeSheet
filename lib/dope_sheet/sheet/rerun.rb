# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class Rerun < Data.define(:scene, :clock)
      include Voice

      def given(range) = clock.passes(range).flat_map { it.cues(scene, range) }
    end
  end
end

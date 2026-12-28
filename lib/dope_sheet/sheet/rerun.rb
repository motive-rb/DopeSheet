# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class Rerun < Data.define(:scene, :clock)
      include Known

      def initialize(scene:, clock:)
        @known = {}
        super
      end

      def given(range) = clock.passes(range).flat_map { it.cues(scene, range) }

      def rows(name) = scene.rows(name).empty? ? [] : [known.row_of(name)]
    end
  end

  # A clock gives a scene's cues this way.
  Rerun = Sheet::Rerun
  private_constant :Rerun

  class Sheet
    private_constant :Rerun
  end
end

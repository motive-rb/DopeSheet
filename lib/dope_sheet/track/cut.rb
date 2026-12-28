# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Cut < Move
      def others = []

      def trip(timing) = arrival(Timing.at(timing.start))

      def arrival(timing) = Hold.new(timing:, move: self)
    end
    private_constant :Cut
  end
end

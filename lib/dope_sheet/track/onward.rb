# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Onward < Entry
      def self.along(route, leg) = new(change: leg.passage.trip, leg:, route:)

      def changes = []
    end
    private_constant :Onward
  end
end

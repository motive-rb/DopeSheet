# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  module Part
    def on(clock) = Clocked.new(part: self, clock:)

    def cues_in(_range) = []

    def crossings(within:, of: nil, every: nil) = Crossing.all(self, Crossing::Mark.told(of, every), within)
  end
end

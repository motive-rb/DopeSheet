# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clocked < Data.define(:part, :clock)
    include Part

    def self.of(part, clock) = case part
      when Part then part.on(clock)
      else new(part:, clock:)
    end

    def at(time) = part.at(clock.at(time))

    def cues_in(range) = heard.cues_in(range)

    def heard = Voice.of(part).on(clock)
  end
  private_constant :Clocked
end

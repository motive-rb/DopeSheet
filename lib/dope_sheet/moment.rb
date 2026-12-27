# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  module Moment
    GRAIN = 0.000_001

    def self.come?(moment, time) = !to_come?(moment, time)

    def self.to_come?(moment, time)
      # The difference between two Floats this near each other is exact, where
      # adding the grain to one of them would round.
      moment - time > GRAIN
    end

    def self.in?(moment, range) = come?(range.begin || -Float::INFINITY, moment) && by_end?(moment, range)

    private_class_method def self.by_end?(moment, range)
      finish = range.end || Float::INFINITY
      range.exclude_end? ? to_come?(finish, moment) : come?(moment, finish)
    end
  end
end

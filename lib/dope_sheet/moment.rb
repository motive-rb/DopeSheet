# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  module Moment
    GRAIN = 0.000_001

    # Twice that, so that rounding can't leave out what counts as falling at the end
    # of a range.
    ROOM = 2 * GRAIN
    private_constant :ROOM

    def self.come?(moment, time) = !to_come?(moment, time)

    def self.to_come?(moment, time)
      # The difference between two Floats this near each other is exact, where
      # adding the grain to one of them would round.
      moment.to_f - time > GRAIN
    end

    def self.before(time) = time - ROOM

    def self.since(moment, time) = [0.0, time.to_f - moment].max.round(6) #: Float

    def self.in?(moment, range) = come?(range.begin || -Float::INFINITY, moment) && by_end?(moment, range)

    def self.around(range) = Range.new((range.begin || -Float::INFINITY) - ROOM, (range.end || Float::INFINITY) + ROOM)

    def self.span(times) = Range.new(times.fetch(0), times.fetch(-1))

    private_class_method def self.by_end?(moment, range)
      finish = range.end || Float::INFINITY
      range.exclude_end? ? to_come?(finish, moment) : come?(moment, finish)
    end
  end
  private_constant :Moment
end

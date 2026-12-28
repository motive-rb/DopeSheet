# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing < Floating.define(:time, :mark, :rising)
    # How far apart two numbers can be and still differ only by rounding: this much,
    # and more for numbers so great that a Float rounds them by more.
    HAIR = 1e-10
    SHARE = 1e-12
    private_constant :HAIR, :SHARE

    alias rising? rising

    def self.all(part, range, **told) = around(part, Mark.told(**told), range).select { Moment.in?(it.time, range) }

    private_class_method def self.around(part, marks, range) = Search.new(lens: Lens.new(part:), marks:, film: Moment.around(range)).crossings

    def self.leeway(number) = HAIR + (number.abs * SHARE)
  end
end

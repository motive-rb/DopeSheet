# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Cue < Floating.define(:time, :name, :details, :direction)
    OTHER = { forward: :backward, backward: :forward }.freeze
    private_constant :OTHER

    def initialize(time:, name:, details: {}, direction: :forward) = super

    def later(seconds) = with(time: time + seconds)

    def replayed(time, way) = with(time:, direction: way.negative? ? OTHER.fetch(direction) : direction)
  end
end

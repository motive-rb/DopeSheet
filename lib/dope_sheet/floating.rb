# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Floating < Data
    def self.of(number) = number.is_a?(Integer) ? number.to_f : number

    def self.change(change) = change.is_a?(Track::Move) ? move(change) : of(change)

    private_class_method def self.move(move) = move.with(to: of(move.to), bend: of(move.bend))

    def initialize(**members) = super(**members.transform_values { Floating.of(it) })
  end
  private_constant :Floating
end

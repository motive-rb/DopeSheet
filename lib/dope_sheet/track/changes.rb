# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Changes < Data.define(:steps, :ease)
      def self.moves(steps, ease: :linear, **changes) = new(steps:, ease:).moves(changes)

      def moves(changes) = changes.to_h { |name, change| [name, checked(name, kind(name).along(ease, numbered(name, change)))] }

      private def numbered(name, change) = steps.include?(name) ? change : Floating.change(change)

      private def kind(name) = steps.include?(name) ? Cut : Move

      private def checked(name, move) = move.others.each { refuse(name, it) } && move

      private def refuse(name, other) = raise(TypeError, format("channel %p takes a number, not %p, since it isn't in steps: %p", name, other, steps))
    end
    private_constant :Changes
  end
end

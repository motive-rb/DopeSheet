# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Drawing < Data.define(:arc, :halves)
      # How far a look can be from the parabola through the looks around it, in seconds
      # of the scene.
      FINE = 1e-6
      private_constant :FINE

      def self.of(arc) = new(arc:, halves: arc.halves)

      def self.all(arc) = arc.halves.flat_map(&:halves).flat_map { of(it).arcs }

      def arcs = close? ? halves : halves.flat_map { Drawing.of(it).arcs }

      private def close? = arc.short? || halves.all? { fine?(it.bend) }

      private def fine?(half) = astray(half) <= FINE

      # Half as much of one parabola is bent a quarter as much.
      private def astray(half) = arc.seconds(half - quarter).abs

      private def quarter = arc.bend / 4
    end
    private_constant :Drawing
  end
end

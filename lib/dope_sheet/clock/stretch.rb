# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Stretch < Arc
      # How far the middle of a jump has to be from halfway, in seconds of the scene. A
      # corner in an arc as short as a jump's gets nowhere near it.
      JUMP = 1e-4
      private_constant :JUMP

      def seconds(number) = number

      def way_at(time) = view.at(time + LATER) <=> view.at(time)

      def jump? = short? && bend.abs > leeway

      private def reach(time) = view.at(window.nearest(time))

      # However steep a curve is, its middle is some way between its ends. That of a jump
      # is at one of them.
      private def leeway = [JUMP, rise.abs / 4].max
    end
    private_constant :Stretch
  end
end

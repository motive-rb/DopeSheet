# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    module Bounded
      def window = Window.new(from: first.time, to: last.time)

      def length = last.time - first.time

      def rise = first.to(last)

      def level = first.number + (rise / 2)

      def near = first.time.negative? ? last : first
    end
    private_constant :Bounded
  end
end

# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Window < Data.define(:from, :to)
      def halfway = (from + to) / 2.0

      def nearest(time) = time.clamp(from, to)

      def shared(from, to) = nearest(to) - nearest(from)
    end
    private_constant :Window
  end
end

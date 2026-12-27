# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Closer < Data.define(:part, :window, :points)
      def looks = windows.reject(&:narrow?).map { Look.at(part, it) }

      private def windows = jump&.split(window) || window.halves

      private def jump = Gap.widest(gaps).jump(part)

      private def gaps = points.each_cons(2).map { Gap.across(it) }
    end
  end
end

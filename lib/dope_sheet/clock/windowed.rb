# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    module Windowed
      def over(film) = Range.new(index(film.begin), index(film.end))

      def windows(film) = over(film).map { window(it) }
    end
    private_constant :Windowed
  end
end

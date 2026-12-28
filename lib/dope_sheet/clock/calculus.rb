# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Slopes < Data.define(:terms)
      def to_a = terms.each_index.map { every_other(it + 1) }

      private def every_other(index) = steeps.drop(index).each_slice(2).sum(0.0, &:first)

      private def steeps = terms.map.with_index { |term, index| 2 * index * term }
    end
  end
end

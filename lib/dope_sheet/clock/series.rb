# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Series < Data.define(:terms)
      def at(place) = Waves.new(place:).sum(terms) - level

      def level = terms.fetch(0) / 2

      def steady? = terms.drop(1).all?(&:zero?)

      def clear(blur) = with(terms: terms.first(1 + strongest_last(blur)))

      def scaled(factor) = with(terms: terms.map { it * factor })

      def slope = with(terms: Slopes.new(terms:).to_a)

      def integral = with(terms: Areas.new(terms:).to_a)

      private def strongest_last(blur) = terms.rindex { it.abs > blur } || 0
    end
  end
end

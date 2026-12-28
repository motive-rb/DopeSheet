# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Sweep < Data.define(:search, :looks)
      def gaits = search.near?(numbers) ? nearby : []

      private def nearby = (interval.length <= Lens::INSTANT) ? [Step.new(lens:, interval:).gait] : closer

      private def closer = bow.close? ? walks : search.gaits(halves)

      private def halves = [looks.first(3), looks.last(3)]

      private def walks = Way.new(lens:, interval:, turn: bow.turn).walks

      private def bow = Bow.new(numbers)

      private def numbers = looks.map(&:number)

      private def interval = Interval.across(looks)

      private def lens = search.lens
    end
    private_constant :Sweep
  end
end

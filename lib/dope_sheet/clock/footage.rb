# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Footage < Data.define(:runs)
      def self.join(footages) = new(runs: footages.flat_map(&:runs))

      def self.lead(footages) = enough(footages) { |lead, before| join([before, lead]) }

      def self.tail(footages) = enough(footages) { |tail, after| join([tail, after]) }

      private_class_method def self.enough(footages) = footages.reduce(join([])) { |whole, footage| whole.enough? ? (break whole) : yield(whole, footage) }

      def enough? = travel > 2 * Moment::GRAIN

      def passes = [first.rolling, *takes.drop(1)].flat_map(&:passes)

      private def first = takes.fetch(0)

      private def takes = runs.slice_when { |before, after| before.cuts_to?(after) }.map { Take.of(it) }

      private def travel = points.each_cons(2).sum(0.0) { Gap.across(it).rise }

      private def points = runs.flat_map { [it.first, it.last] }
    end
  end
end

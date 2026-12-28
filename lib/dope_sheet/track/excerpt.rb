# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Excerpt < Data.define(:entries)
      def self.of(plan, film) = new(entries: up_to_next(plan, film.end).drop(early(plan, film.begin)))

      def self.at(plan, time) = new(entries: up_to(plan, time).drop(plan.started(Moment.before(time))))

      private_class_method def self.up_to(plan, time) = plan.entries.first(plan.started(time))

      private_class_method def self.up_to_next(plan, time) = plan.entries.first(plan.started(time) + 1)

      # One more than is under way then, since corners that near each other count as one.
      private_class_method def self.early(plan, time) = [plan.started(time) - 2, 0].max

      def cut? = entries.flat_map(&:changes).any? { it.timing.cut? }

      def corners = entries.zip(ends).flat_map { |entry, till| entry.corners(till || Float::INFINITY) }

      private def ends = entries.drop(1).map(&:start)
    end
    private_constant :Excerpt
  end
end

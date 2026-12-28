# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class Row < Data.define(:cues)
      def self.gather(cues) = new(cues: cues.each_with_object([]) { |cue, row| place(cue, row) })

      def self.place(cue, row) = row.insert(fallen(row, cue.time), cue)

      def self.fallen(row, time) = row.bsearch_index { Moment.to_come?(it.time, time) } || row.size

      def add(cue) = with(cues: Row.place(cue, cues.dup))

      def by_name = cues.group_by(&:name).transform_values { Row.new(cues: it) }

      def cues_in(range) = cues.select { Moment.in?(it.time, range) }

      def latest(time)
        # Cues within a microsecond of each other needn't be in order of time, so one
        # that has fallen can come after one that hasn't.
        nearly(time).reverse_each.find { Moment.come?(it.time, time) }
      end

      private def nearly(time) = cues.first(Row.fallen(cues, Moment.around(..time).end))
    end
  end

  # Recall gathers cues as a sheet does.
  Row = Sheet::Row
  private_constant :Row

  class Sheet
    private_constant :Row
  end
end

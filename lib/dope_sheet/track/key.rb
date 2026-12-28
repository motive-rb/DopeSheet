# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Key < Floating.define(:time, :values)
      def self.all(rig) = rig.marks.times.map { new(time: it, values: rig.at(it)) }
    end
  end
end

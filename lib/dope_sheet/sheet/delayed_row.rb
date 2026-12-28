# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class DelayedRow < Data.define(:row, :start)
      def latest(time) = start.delay(row.latest(start.at(time)))
    end
    private_constant :DelayedRow
  end
end

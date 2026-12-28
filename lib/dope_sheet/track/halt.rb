# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Halt < Hold
      def join(entry) = entry.turn(self, Route.to(self))
    end
    private_constant :Halt
  end
end

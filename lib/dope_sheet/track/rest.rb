# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Rest < Data.define(:to)
      def at(_time) = to

      def corners = []

      def going(_time) = Nudges::NONE
    end
    private_constant :Rest
  end
end

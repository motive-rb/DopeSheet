# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Mark < Data.define(:number)
      def between(reach) = near?(reach) ? [number] : []

      def near?(reach) = reach.blurred.covers?(number)
    end
  end
end

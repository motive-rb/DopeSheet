# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Beat
    class Unmetered
      def count(_bar, _beat) = refuse

      def position(_count) = refuse

      private def refuse = raise(ArgumentError, "this beat wasn't told how many beats are in a bar, so give Beat.new a bar:, such as bar: 4")
    end
    private_constant :Unmetered
  end
end

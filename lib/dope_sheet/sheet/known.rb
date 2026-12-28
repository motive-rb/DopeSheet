# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    module Known
      include Voice
      include Remembering

      private def known = @known[:cues] ||= CueList.gather(cues)
    end
    private_constant :Known
  end
end

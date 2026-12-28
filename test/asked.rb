# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "delegate"

# A time that counts how often it's compared with another number, so that a
# test can say how much work an answer takes without timing it.
class Asked < SimpleDelegator
  attr_reader :comparisons

  def initialize(time)
    super
    @comparisons = 0
  end

  def <(other)
    @comparisons += 1
    __getobj__ < other
  end

  # DopeSheet compares two times by the difference between them.
  def -(other)
    @comparisons += 1
    __getobj__ - other
  end

  # Ruby calls this when the other number comes first, as in 1.0 > asked.
  def coerce(other)
    @comparisons += 1
    [other, __getobj__]
  end
end

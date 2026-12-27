# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"

# Alibi reads what is in a file, so it can't ban a file that keeps code from a
# check by its name alone, as an empty .document does.
class UnreadFilesTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  # The REUSE tool asks a license's text and its own settings for no license,
  # and an empty file has nothing to license.
  UNLICENSED = -> (path) { path.start_with?("LICENSES/") || path == "REUSE.toml" || File.empty?(File.join(ROOT, path)) }

  # RDoc and Conveyance read only what a .document lists in its folder.
  def test_no_document_file_keeps_code_from_rdoc_and_conveyance = assert_empty(files.select { File.basename(it) == ".document" })

  def test_the_reuse_tool_reads_every_file
    read = JSON.parse(output_of("reuse", "lint", "--json")).fetch("files").map { it.fetch("path") }

    assert_empty files.reject(&UNLICENSED) - read
  end

  private def files = output_of("git", "ls-files", "-z", "--cached", "--others", "--exclude-standard").split("\0").select { File.exist?(File.join(ROOT, it)) }

  private def output_of(*command) = IO.popen(command, chdir: ROOT, &:read)
end

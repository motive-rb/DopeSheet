# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require "fileutils"
require "rbconfig"
require "tmpdir"

# tasks/run_tests.rb fails a package whose tests leave any line, branch, or
# method of a file of its lib/ unrun. Each gap here is one among a thousand, so
# that a lowered minimum passes it, and a criterion that is turned off passes
# the gap that it alone counts.
class RunTestsTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  # Code that the test below runs whole, a thousand lines, branches, and
  # methods of it, so that each gap added to it is small.
  COVERED = <<~RUBY.freeze
    module Subject
    #{(1..1000).map { "  def self.method#{it}(flag) = (#{it} if flag)" }.join("\n")}

      def self.all(flag)
        total = 0
    #{(1..1000).map { "    total += method#{it}(flag).to_i" }.join("\n")}
        total
      end
  RUBY

  TEST = <<~RUBY
    require_relative "../lib/subject"

    class SubjectTest < Minitest::Test
      def test_runs = [true, false].each { assert Subject.all(it) }
    end
  RUBY

  def test_passes_a_package_whose_tests_run_all_of_it = assert_predicate run_tests(COVERED), :success?

  def test_fails_at_a_line_that_no_test_runs
    result = run_tests("#{COVERED}\n  def self.spare\n    yield\n  rescue ArgumentError\n    nil\n  end\n  spare { 1 }\n")

    assert_match(/^Line coverage by file .* below/, result.output)
  end

  def test_fails_at_a_branch_that_no_test_takes
    result = run_tests("#{COVERED}\n  def self.spare(flag)\n    (1 if flag)\n  end\n  spare(true)\n")

    assert_match(/^Branch coverage by file .* below/, result.output)
  end

  def test_fails_at_a_method_that_no_test_calls = assert_match(/^Method coverage by file .* below/, run_tests("#{COVERED}\n  def self.spare = nil\n").output)

  def test_fails_at_a_file_that_no_test_loads = assert_match(/below/, run_tests(COVERED, "unloaded.rb" => "def unloaded\n  nil\nend\n").output)

  Result = Data.define(:output, :status) do
    def success? = status.success?
  end

  private def run_tests(subject, others = {})
    Dir.mktmpdir("dope_sheet-run-tests-") do |package|
      write(package, others.transform_keys { "lib/#{it}" }.merge("lib/subject.rb" => "#{subject}end\n", "test/subject_test.rb" => TEST))
      Result.new(*Open3.capture2e(RbConfig.ruby, File.join(ROOT, "tasks/run_tests.rb"), package, File.join(package, "test/subject_test.rb"), chdir: ROOT))
    end
  end

  private def write(package, files)
    files.each do |path, content|
      file = File.join(package, path)
      FileUtils.mkdir_p(File.dirname(file))
      File.write(file, content)
    end
  end
end

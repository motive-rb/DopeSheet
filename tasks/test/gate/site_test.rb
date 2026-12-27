# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "tmpdir"
require "gate/git_hook"
require "gate/site"

class SiteTest < Minitest::Test
  # A program that writes what it finds to the file it is given: the files of
  # the commit that HEAD points to, the content of a.txt there, the tags, the
  # commit's parents, and the arguments after the report.
  REPORT = <<~RUBY
    require "json"
    report = ARGV.shift
    found = [`git ls-tree -r --name-only HEAD`.split, `git show HEAD:a.txt`, `git tag`.split, `git rev-list --count HEAD`.to_i, ARGV]
    File.write(report, JSON.generate(found))
  RUBY

  def test_builds_the_working_tree_without_the_ignored_files = in_repository do |root, report|
    assert site(root, report).run
    files, content, = found(report)

    assert_equal [%w[.gitignore a.txt new.txt], "changed\n"], [files, content]
  end

  def test_builds_on_the_commits_and_tags_that_the_repository_has = in_repository do |root, report|
    site(root, report).run

    assert_equal [["v1.0.0"], 2], found(report)[2, 2]
  end

  def test_gives_the_command_a_folder_to_write_to_outside_the_repository = in_repository do |root, report|
    site(root, report).run
    option, folder = found(report)[4]

    assert_equal "--output", option
    refute_includes folder, root
  end

  def test_builds_a_repository_without_a_commit = Dir.mktmpdir("dope_sheet-site-") do |folder|
    root = File.join(folder, "root")
    git(folder, "init", "--quiet", root)
    File.write(File.join(root, "a.txt"), "first\n")
    report = File.join(folder, "report")

    assert site(root, report).run
    assert_equal 1, found(report)[3]
  end

  def test_fails_when_the_command_fails = in_repository { |root, _| refute Gate::Site.new(root, command: %w[false]).run }

  def test_raises_outside_a_repository = Dir.mktmpdir("dope_sheet-site-") { |root| assert_raises(RuntimeError) { Gate::Site.new(root, command: %w[true]).run } }

  private def site(root, report) = Gate::Site.new(root, command: [Gem.ruby, "-e", REPORT, report])

  private def found(report) = JSON.parse(File.read(report))

  private def in_repository
    Dir.mktmpdir("dope_sheet-site-") do |folder|
      root = File.join(folder, "root")
      git(folder, "init", "--quiet", root)
      write(root, ".gitignore" => "ignored.txt\n", "a.txt" => "committed\n")
      git(root, "add", "--all")
      git(root, "-c", "user.name=t", "-c", "user.email=t@example.invalid", "commit", "--quiet", "--no-gpg-sign", "--message", "first")
      git(root, "tag", "v1.0.0")
      write(root, "a.txt" => "changed\n", "new.txt" => "untracked\n", "ignored.txt" => "ignored\n")
      yield root, File.join(folder, "report")
    end
  end

  private def write(root, files) = files.each { |name, content| File.write(File.join(root, name), content) }

  private def git(root, *) = assert(system(Gate::GitHook::VARIABLES, "git", *, chdir: root))
end

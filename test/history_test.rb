require "test_helper"

class HistoryTest < Minitest::Test
  def test_every_year_renders_with_no_link_index
    src = File.read(File.join(Site::ROOT, "_includes/gac-history.md")) # the 2025 file, never edited
    headings = src.lines.count { _1.start_with?("### ") }
    assert_operator headings, :>=, 25
    d = Site.html(Site.build, "/history/")
    assert_nil d.at_css("#markdown-toc"), "Vanessa dropped the year-link chips"
    assert_equal headings, d.css("main h3").size
    assert_match(/\A1989/, d.at_css("main h3").text.strip)
  end
end
